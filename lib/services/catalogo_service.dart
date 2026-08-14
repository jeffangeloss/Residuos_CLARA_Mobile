import 'package:get/get.dart';

import '../models/catalogos.dart';
import 'api_client.dart';

/// Catálogos institucionales, cacheados durante la sesión.
///
/// Se piden una vez al arrancar y no vuelven a viajar: son datos maestros que
/// no cambian a mitad de una visita, y pedirlos en cada pantalla añadiría una
/// espera en medio de la captura, que es lo que se hace de pie en un
/// laboratorio con guantes puestos.
class CatalogoService extends GetxService {
  CatalogoService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  static CatalogoService get to => Get.find();

  final Rxn<Catalogos> catalogos = Rxn<Catalogos>();
  final RxBool cargando = false.obs;
  final RxnString error = RxnString();

  bool get disponibles => catalogos.value != null;

  Future<Catalogos?> cargar({bool forzar = false}) async {
    if (!forzar && catalogos.value != null) return catalogos.value;

    cargando.value = true;
    error.value = null;
    try {
      final datos = await _api.obtener('/api/v1/catalogos');
      catalogos.value = Catalogos.fromJson(datos as Map<String, dynamic>);
      return catalogos.value;
    } on ApiException catch (fallo) {
      error.value = fallo.mensaje;
      return null;
    } finally {
      cargando.value = false;
    }
  }

  List<Dependencia> get dependencias => catalogos.value?.dependencias ?? const [];

  List<Laboratorio> laboratoriosDe(String? dependencia) =>
      catalogos.value?.dependenciaPorNombre(dependencia)?.laboratorios ?? const [];

  List<TipoEnvase> get tiposEnvase => catalogos.value?.tiposEnvase ?? const [];

  List<CategoriaUlima> get categorias => catalogos.value?.categorias ?? const [];

  List<String> get origenes => catalogos.value?.origenes ?? const ['Académico', 'Proyecto', 'Otros'];

  List<String> get estadosFisicos =>
      catalogos.value?.estadosFisicos ?? const ['Líquido', 'Sólido'];

  /// Política de pesaje del backend. Si no se pudo consultar, se asume la más
  /// estricta: es preferible pedir un peso de más que aceptar una declaración
  /// que el servidor va a rechazar después.
  bool get exigirPesajeEnKg => catalogos.value?.exigirPesajeEnKg ?? true;
}
