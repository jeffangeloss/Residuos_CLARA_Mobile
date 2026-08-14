import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../models/catalogos.dart';
import '../../models/persona.dart';
import '../../models/residuo.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/catalogo_service.dart';
import '../../services/personal_service.dart';
import '../../services/sesion_service.dart';

/// Registro de visita: abrir la cabecera y ver los residuos declarados en ella.
class VisitaController extends GetxController {
  VisitaController({
    required this.sesion,
    required this.catalogos,
    required this.personal,
  });

  final SesionService sesion;
  final CatalogoService catalogos;
  final PersonalService personal;

  final RxBool cargando = false.obs;
  final RxBool abriendo = false.obs;
  final RxnString error = RxnString();

  // Campos de la cabecera.
  final Rxn<Dependencia> dependencia = Rxn<Dependencia>();
  final Rxn<Laboratorio> laboratorio = Rxn<Laboratorio>();
  final Rxn<Persona> encargado = Rxn<Persona>();
  final Rxn<Persona> elaboradoPor = Rxn<Persona>();
  final RxString telefono = ''.obs;
  final Rx<DateTime> fecha = DateTime.now().obs;

  List<Residuo> get residuos => sesion.residuos;

  @override
  void onInit() {
    super.onInit();
    cargarDatosMaestros();
  }

  Future<void> cargarDatosMaestros() async {
    cargando.value = true;
    error.value = null;
    try {
      await Future.wait([catalogos.cargar(), personal.cargar()]);
      if (catalogos.error.value != null) error.value = catalogos.error.value;
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      cargando.value = false;
    }
  }

  /// Al cambiar de dependencia hay que soltar el laboratorio y el encargado:
  /// pertenecen a la dependencia anterior. Hay laboratorios homónimos en dos
  /// facultades, así que conservar la elección asignaría la visita al lugar
  /// equivocado sin que se note.
  void elegirDependencia(Dependencia? nueva) {
    dependencia.value = nueva;
    laboratorio.value = null;
    encargado.value = null;
  }

  List<Laboratorio> get laboratoriosDisponibles =>
      dependencia.value?.laboratorios ?? const [];

  List<Persona> get encargadosDisponibles =>
      personal.encargados(dependencia: dependencia.value?.nombre);

  List<Persona> get elaboradoresDisponibles => personal.elaboradores();

  String get fechaIso => DateFormat('yyyy-MM-dd').format(fecha.value);

  String get fechaLegible => DateFormat('d MMMM y', 'es').format(fecha.value);

  /// Qué falta para poder abrir la visita, o null si ya se puede.
  String? get loQueFalta {
    if (dependencia.value == null) return 'Indique la dependencia';
    if (laboratorio.value == null) return 'Indique el laboratorio';
    if (encargado.value == null) return 'Indique el encargado del laboratorio';
    return null;
  }

  bool get puedeAbrir => loQueFalta == null && !abriendo.value;

  Future<void> abrirVisita() async {
    if (!puedeAbrir) return;

    abriendo.value = true;
    error.value = null;
    try {
      final registro = await sesion.servicio.abrirVisita(
        dependencia: dependencia.value!.nombre,
        laboratorio: laboratorio.value!.nombre,
        responsableEncargado: encargado.value!.nombre,
        elaboradoPor: elaboradoPor.value?.nombre,
        fecha: fechaIso,
        telefonoContacto: telefono.value,
      );
      await sesion.abrir(registro);
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      abriendo.value = false;
    }
  }

  Future<void> refrescar() async {
    cargando.value = true;
    error.value = null;
    try {
      await sesion.refrescar();
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      cargando.value = false;
    }
  }

  void cerrarVisita() => sesion.cerrar();

  void declararResiduo() => Get.toNamed(Rutas.asistente);

  void verPropuesta(Residuo residuo) {
    sesion.seleccionar(residuo);
    Get.toNamed(Rutas.propuesta);
  }
}
