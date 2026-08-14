import 'package:get/get.dart';

import '../../models/kardex.dart';
import '../../models/residuo.dart';
import '../../services/api_client.dart';
import '../../services/sesion_service.dart';

/// Traza de custodia de un residuo, y avance de su ciclo de vida.
class KardexController extends GetxController {
  KardexController({required this.sesion});

  final SesionService sesion;

  final RxList<MovimientoKardex> movimientos = <MovimientoKardex>[].obs;
  final RxBool cargando = false.obs;
  final RxBool moviendo = false.obs;
  final RxnString error = RxnString();

  Residuo? get residuo => sesion.seleccionado.value;

  /// Transiciones permitidas desde cada estado. Es el mismo ciclo de vida que
  /// valida el backend; aquí solo sirve para no ofrecer lo que va a rechazar.
  /// DISPUESTO es terminal: el residuo ya salió con el operador.
  static const Map<String, List<String>> transiciones = {
    'GENERADO': ['EN_TRASLADO', 'EN_EVALUACION'],
    'EN_EVALUACION': ['GENERADO', 'EN_TRASLADO'],
    'EN_TRASLADO': ['ALMACENADO', 'EN_EVALUACION'],
    'ALMACENADO': ['EN_TRASLADO', 'DISPUESTO'],
    'DISPUESTO': [],
  };

  List<String> get destinosPosibles => transiciones[residuo?.estado] ?? const [];

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  Future<void> cargar() async {
    final actual = residuo;
    if (actual == null) return;

    cargando.value = true;
    error.value = null;
    try {
      movimientos.assignAll(await sesion.servicio.kardexDe(actual.idResiduo));
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      cargando.value = false;
    }
  }

  Future<void> avanzarA(String destino) async {
    final actual = residuo;
    if (actual == null) return;

    moviendo.value = true;
    error.value = null;
    try {
      await sesion.servicio.cambiarEstado(actual.idResiduo, destino, sesion.revisor);
      await sesion.refrescar();
      await cargar();
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      moviendo.value = false;
    }
  }

  /// Etiqueta legible de un movimiento.
  static String tituloDe(MovimientoKardex movimiento) {
    return switch (movimiento.motivo) {
      'generacion_laboratorio' => 'Generación en el laboratorio',
      'traslado_acopio' => 'Traslado al punto de acopio',
      'entrega_eors' => 'Entrega al operador de residuos',
      'censo_inicial' => 'Censo inicial',
      _ => 'Corrección',
    };
  }
}
