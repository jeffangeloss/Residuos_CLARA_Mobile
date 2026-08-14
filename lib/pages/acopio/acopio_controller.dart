import 'package:get/get.dart';

import '../../models/kardex.dart';
import '../../models/residuo.dart';
import '../../services/api_client.dart';
import '../../services/sesion_service.dart';

/// Verificador de acopio: si un conjunto de residuos puede compartir espacio.
///
/// Se evalúa contra los residuos realmente declarados y contra la matriz 11×11
/// del CSBQR persistida en la base. Antes el móvil comparaba contra cuatro
/// residuos escritos en el código, y el veredicto se derivaba en tiempo de
/// ejecución: 24 combinaciones que la matriz marca NUNCA respondían SEGREGAR,
/// que es permisivo.
class AcopioController extends GetxController {
  AcopioController({required this.sesion});

  final SesionService sesion;

  final RxList<Residuo> disponibles = <Residuo>[].obs;
  final RxSet<String> elegidos = <String>{}.obs;
  final Rxn<Compatibilidad> veredicto = Rxn<Compatibilidad>();
  final RxBool cargando = false.obs;
  final RxBool verificando = false.obs;
  final RxnString error = RxnString();

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  /// Residuos que pueden ir al acopio.
  ///
  /// Se excluyen los ya dispuestos: salieron con el operador y no están en el
  /// campus. Un residuo entregado no puede entrar en la comprobación de qué
  /// se junta con qué.
  Future<void> cargar() async {
    cargando.value = true;
    error.value = null;
    try {
      final residuos = await sesion.servicio.listarResiduos();
      disponibles.assignAll(residuos.where((r) => r.estado != 'DISPUESTO'));
      elegidos.removeWhere(
        (id) => !disponibles.any((r) => r.idResiduo == id),
      );
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      cargando.value = false;
    }
  }

  void alternar(Residuo residuo) {
    if (elegidos.contains(residuo.idResiduo)) {
      elegidos.remove(residuo.idResiduo);
    } else {
      elegidos.add(residuo.idResiduo);
    }
    // El veredicto anterior deja de valer en cuanto cambia la selección.
    veredicto.value = null;
  }

  List<Residuo> get seleccionados =>
      disponibles.where((r) => elegidos.contains(r.idResiduo)).toList();

  /// Grupos de compatibilidad presentes en la selección, sin repetir.
  List<String> get gruposElegidos =>
      seleccionados.map((r) => r.grupoCompatibilidad).toSet().toList();

  bool get puedeVerificar => elegidos.length >= 2 && !verificando.value;

  Future<void> verificar() async {
    if (!puedeVerificar) return;

    verificando.value = true;
    error.value = null;
    try {
      veredicto.value = await sesion.servicio.verificarAcopio(gruposElegidos);
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      verificando.value = false;
    }
  }

  void limpiar() {
    elegidos.clear();
    veredicto.value = null;
  }
}
