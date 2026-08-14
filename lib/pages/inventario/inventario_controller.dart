import 'package:get/get.dart';

import '../../models/residuo.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/sesion_service.dart';

/// Historial de residuos declarados, más allá de la visita en curso.
class InventarioController extends GetxController {
  InventarioController({required this.sesion});

  final SesionService sesion;

  final RxList<Residuo> residuos = <Residuo>[].obs;
  final RxBool cargando = false.obs;
  final RxnString error = RxnString();

  /// Filtro por estado del ciclo de vida. Vacío significa todos.
  final RxString estado = ''.obs;

  static const estados = ['GENERADO', 'EN_EVALUACION', 'EN_TRASLADO', 'ALMACENADO', 'DISPUESTO'];

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  Future<void> cargar() async {
    cargando.value = true;
    error.value = null;
    try {
      residuos.assignAll(
        await sesion.servicio.listarResiduos(
          estado: estado.value.isEmpty ? null : estado.value,
        ),
      );
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      cargando.value = false;
    }
  }

  void filtrarPor(String nuevoEstado) {
    estado.value = estado.value == nuevoEstado ? '' : nuevoEstado;
    cargar();
  }

  /// Residuos cuya propuesta nadie ha revisado. Es la cola de trabajo del CSBQR.
  int get sinRevisar => residuos.where((r) => r.pendienteDeRevision).length;

  void abrir(Residuo residuo) {
    sesion.seleccionar(residuo);
    Get.toNamed(Rutas.propuesta);
  }
}
