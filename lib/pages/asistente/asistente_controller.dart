import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/catalogos.dart';
import '../../models/persona.dart';
import '../../models/residuo.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/catalogo_service.dart';
import '../../services/personal_service.dart';
import '../../services/sesion_service.dart';

/// Los cinco indicadores explícitos de peligrosidad.
///
/// Marcar uno fija la categoría directamente: quien tiene el envase delante
/// sabe que es punzocortante mejor que cualquier deducción sobre su nombre.
/// Son excluyentes porque cada uno determina una categoría distinta, y dos
/// categorías a la vez no significan nada.
enum Indicador {
  punzocortante('Es punzocortante', Icons.content_cut),
  biologico('Es biológico', Icons.coronavirus_outlined),
  aerosol('Es aerosol o presurizado', Icons.air),
  envaseVacio('Es envase vacío', Icons.delete_sweep_outlined),
  desconocido('Composición desconocida', Icons.help_outline);

  const Indicador(this.texto, this.icono);

  final String texto;
  final IconData icono;
}

/// Asistente de captura de un envase, en tres pasos.
class AsistenteController extends GetxController {
  AsistenteController({
    required this.sesion,
    required this.catalogos,
    required this.personal,
    ImagePicker? camara,
  }) : _camara = camara ?? ImagePicker();

  final SesionService sesion;
  final CatalogoService catalogos;
  final PersonalService personal;
  final ImagePicker _camara;

  static const int totalPasos = 3;

  final RxInt paso = 1.obs;
  final RxBool guardando = false.obs;
  final RxBool subiendoFoto = false.obs;
  final RxnString error = RxnString();

  // Paso 1 — actividad, insumos, indicadores y responsable.
  final actividad = TextEditingController();
  final descripcion = TextEditingController();
  final nuevoInsumo = TextEditingController();
  final RxString origen = 'Académico'.obs;
  final RxList<String> insumos = <String>[].obs;
  final Rxn<Indicador> indicador = Rxn<Indicador>();
  final Rxn<Persona> responsable = Rxn<Persona>();

  // Paso 2 — pesaje, envase y dimensiones.
  final pesoBruto = TextEditingController();
  final tara = TextEditingController();
  final ancho = TextEditingController();
  final alto = TextEditingController();
  final profundidad = TextEditingController();
  final Rxn<TipoEnvase> envase = Rxn<TipoEnvase>();

  /// Peso neto en kilogramos, recalculado a cada pulsación.
  final RxDouble netoKg = 0.0.obs;

  // Paso 3 — estado físico, pH y fotografía.
  final RxString estadoFisico = 'Líquido'.obs;
  final RxDouble ph = 7.0.obs;
  final Rxn<File> foto = Rxn<File>();
  final RxnString fotoUrl = RxnString();

  @override
  void onClose() {
    for (final campo in [
      actividad, descripcion, nuevoInsumo,
      pesoBruto, tara, ancho, alto, profundidad,
    ]) {
      campo.dispose();
    }
    super.onClose();
  }

  List<Persona> get generadores =>
      personal.generadores(dependencia: sesion.visita.value?.dependencia);

  // ---------------------------------------------------------------------
  // Insumos
  // ---------------------------------------------------------------------

  /// Añade un insumo, sin repetirlo.
  ///
  /// La tabla tiene unicidad por declaración e insumo, así que un duplicado
  /// enviado al servidor sería un error de integridad y no una entrada válida.
  void agregarInsumo() {
    final texto = nuevoInsumo.text.trim();
    if (texto.isEmpty) return;
    final yaEsta = insumos.any((i) => i.toLowerCase() == texto.toLowerCase());
    if (!yaEsta) insumos.add(texto);
    nuevoInsumo.clear();
  }

  void quitarInsumo(String insumo) => insumos.remove(insumo);

  void alternarIndicador(Indicador elegido) {
    indicador.value = indicador.value == elegido ? null : elegido;
  }

  // ---------------------------------------------------------------------
  // Pesaje
  // ---------------------------------------------------------------------

  double get _bruto => _numero(pesoBruto.text);
  double get _tara => _numero(tara.text);

  void recalcularNeto() {
    netoKg.value = ((_bruto - _tara) / 1000).clamp(0, double.infinity);
  }

  /// La tara mayor que el peso bruto significa que se confundió un campo con
  /// el otro. Se avisa en vez de guardar un neto de cero.
  bool get taraSuperaAlBruto => _tara > 0 && _bruto > 0 && _tara > _bruto;

  static double _numero(String texto) =>
      double.tryParse(texto.trim().replaceAll(',', '.')) ?? 0;

  static double? _opcional(String texto) {
    final valor = double.tryParse(texto.trim().replaceAll(',', '.'));
    return (valor == null || valor <= 0) ? null : valor;
  }

  // ---------------------------------------------------------------------
  // Fotografía
  // ---------------------------------------------------------------------

  /// Toma la foto del envase y la sube.
  ///
  /// Se sube en el momento y no al guardar para que el fallo, si lo hay, se vea
  /// mientras la persona sigue delante del envase y puede repetirla.
  Future<void> capturarFoto({required bool desdeCamara}) async {
    error.value = null;
    try {
      final tomada = await _camara.pickImage(
        source: desdeCamara ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1600,
      );
      if (tomada == null) return;

      foto.value = File(tomada.path);
      subiendoFoto.value = true;
      fotoUrl.value = await sesion.servicio.subirFoto(foto.value!);
    } on ApiException catch (fallo) {
      foto.value = null;
      fotoUrl.value = null;
      error.value = 'La fotografía no se pudo subir: ${fallo.mensaje}';
    } catch (fallo) {
      error.value = 'No se pudo acceder a la cámara: $fallo';
    } finally {
      subiendoFoto.value = false;
    }
  }

  void quitarFoto() {
    foto.value = null;
    fotoUrl.value = null;
  }

  // ---------------------------------------------------------------------
  // Navegación entre pasos
  // ---------------------------------------------------------------------

  /// Qué falta en el paso actual, o null si se puede avanzar.
  String? get loQueFalta {
    switch (paso.value) {
      case 1:
        if (actividad.text.trim().isEmpty) return 'Indique el nombre de la actividad';
        if (descripcion.text.trim().isEmpty) return 'Describa el residuo';
        if (responsable.value == null) return 'Indique quién generó el residuo';
        return null;
      case 2:
        if (catalogos.exigirPesajeEnKg && _bruto <= 0) {
          return 'Toda declaración se pesa en balanza: indique el peso bruto';
        }
        if (taraSuperaAlBruto) return 'La tara no puede superar al peso bruto';
        return null;
      default:
        return null;
    }
  }

  void avanzar() {
    final falta = loQueFalta;
    if (falta != null) {
      error.value = falta;
      return;
    }
    error.value = null;
    if (paso.value < totalPasos) {
      paso.value++;
    } else {
      guardar();
    }
  }

  void retroceder() {
    error.value = null;
    if (paso.value > 1) {
      paso.value--;
    } else {
      // Desde el primer paso se sale del asistente. Se usa `volverAtras` y no
      // `Get.back()` porque al entrar aquí desde la barra inferior la pila
      // queda vacía y no habría a dónde volver.
      volverAtras();
    }
  }

  String get tituloDelPaso {
    switch (paso.value) {
      case 1:
        return 'Actividad, insumos e indicadores';
      case 2:
        return 'Pesaje, envase y dimensiones';
      default:
        return 'Estado físico, pH y evidencia';
    }
  }

  // ---------------------------------------------------------------------
  // Guardado
  // ---------------------------------------------------------------------

  Future<void> guardar() async {
    final visita = sesion.visita.value;
    if (visita == null) {
      error.value = 'No hay ninguna visita abierta.';
      return;
    }

    guardando.value = true;
    error.value = null;
    try {
      final resultado = await sesion.servicio.declararResiduo(
        visita.idRegistro,
        actividad: actividad.text.trim(),
        origen: origen.value,
        responsable: responsable.value!.nombre,
        descripcion: descripcion.text.trim(),
        estadoFisico: estadoFisico.value,
        pesoBrutoG: _bruto,
        taraG: _tara,
        insumos: insumos.toList(),
        ph: ph.value,
        fotoUrl: fotoUrl.value,
        tipoEnvase: envase.value?.nombre,
        anchoCm: _opcional(ancho.text),
        altoCm: _opcional(alto.text),
        profundidadCm: _opcional(profundidad.text),
        esPunzocortante: indicador.value == Indicador.punzocortante,
        esBiologico: indicador.value == Indicador.biologico,
        esAerosol: indicador.value == Indicador.aerosol,
        esEnvaseVacio: indicador.value == Indicador.envaseVacio,
        desconocido: indicador.value == Indicador.desconocido,
      );

      final residuo = Residuo.desdeResultado(
        resultado,
        idRegistro: visita.idRegistro,
        actividad: actividad.text.trim(),
        origen: origen.value,
        responsable: responsable.value!.nombre,
        laboratorio: visita.laboratorio,
        estadoFisico: estadoFisico.value,
        tipoEnvase: envase.value?.nombre,
        fotoUrl: fotoUrl.value,
        ph: ph.value,
        anchoCm: _opcional(ancho.text),
        altoCm: _opcional(alto.text),
        profundidadCm: _opcional(profundidad.text),
        insumos: insumos.toList(),
        fecha: visita.fecha,
      );

      // La lista se relee del servidor, que es quien asigna los códigos
      // definitivos; el residuo recién creado se selecciona para revisarlo.
      await sesion.refrescar();
      sesion.seleccionar(
        sesion.residuos.firstWhereOrNull((r) => r.idResiduo == residuo.idResiduo) ?? residuo,
      );

      Get.offNamed(Rutas.propuesta);
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
      // Si el servidor rechazó el pesaje, el problema está en el paso 2.
      if (fallo.codigoHttp == 422) paso.value = 2;
    } finally {
      guardando.value = false;
    }
  }
}
