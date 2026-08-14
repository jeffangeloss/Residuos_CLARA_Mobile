import 'package:get/get.dart';

import '../../models/catalogos.dart';
import '../../models/residuo.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/catalogo_service.dart';
import '../../services/sesion_service.dart';

/// La propuesta de clasificación y su revisión humana.
///
/// El Gem, que es la autoridad de dominio, dice de su propia salida que "es una
/// ayuda técnica interna; no reemplaza la clasificación legal ni la decisión
/// del CSBQR". Esta pantalla es esa frase hecha interfaz: el sistema propone y
/// una persona acepta o corrige, con el histórico de respaldo —548 nombres de
/// residuo distintos, que ninguna coincidencia de palabras clave clasifica.
class PropuestaController extends GetxController {
  PropuestaController({required this.sesion, required this.catalogos});

  final SesionService sesion;
  final CatalogoService catalogos;

  final RxBool revisando = false.obs;
  final RxnString error = RxnString();

  Residuo? get residuo => sesion.seleccionado.value;

  List<CategoriaUlima> get categorias => catalogos.categorias;

  /// La categoría vigente, con sus datos completos de la ontología.
  CategoriaUlima? get categoriaVigente => catalogos.catalogos.value?.categoriaPorId(
        residuo?.categoriaId,
      );

  /// Incompatibilidades a mostrar. Se prefieren las del catálogo porque traen
  /// el texto literal del Gem, que es el que se imprime en la etiqueta.
  List<String> get incompatibilidades {
    final delCatalogo = categoriaVigente?.incompatibilidades ?? const [];
    return delCatalogo.isNotEmpty ? delCatalogo : (residuo?.incompatibilidades ?? const []);
  }

  Future<void> aceptar() async {
    final actual = residuo;
    if (actual == null) return;

    revisando.value = true;
    error.value = null;
    try {
      final revisado = await sesion.servicio.aceptarPropuesta(
        actual.idResiduo,
        sesion.revisor,
      );
      sesion.actualizar(revisado);
      Get.snackbar(
        'Clasificación confirmada',
        'Queda registrado que ${sesion.revisor} la revisó.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      revisando.value = false;
    }
  }

  Future<void> corregir(CategoriaUlima categoria, {String? motivo}) async {
    final actual = residuo;
    if (actual == null) return;

    revisando.value = true;
    error.value = null;
    try {
      final revisado = await sesion.servicio.corregirCategoria(
        actual.idResiduo,
        categoriaId: categoria.id,
        confirmadaPor: sesion.revisor,
        motivo: motivo,
      );
      sesion.actualizar(revisado);
      Get.snackbar(
        'Clasificación corregida',
        'Ahora es ${categoria.nombre}. La propuesta original se conserva.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
    } finally {
      revisando.value = false;
    }
  }

  void verKardex() => Get.toNamed(Rutas.kardex);

  void verEtiqueta() => Get.toNamed(Rutas.etiqueta);

  void declararOtro() => Get.offNamed(Rutas.asistente);

  void volverALaVisita() => Get.offAllNamed(Rutas.visita);
}
