import 'package:get/get.dart';

import '../models/persona.dart';
import 'api_client.dart';

/// Padrón de personal.
///
/// Es el reemplazo del texto libre. La app ofrece nombres del padrón y solo
/// permite escribir uno nuevo cuando de verdad no está, porque el catálogo no
/// es cerrado: en el histórico hay laboratorios y personas que el formato no
/// lista y que aun así declararon residuos.
class PersonalService extends GetxService {
  PersonalService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  static PersonalService get to => Get.find();

  final RxList<Persona> padron = <Persona>[].obs;
  final RxBool cargando = false.obs;

  Future<List<Persona>> cargar({bool forzar = false}) async {
    if (!forzar && padron.isNotEmpty) return padron;

    cargando.value = true;
    try {
      final datos = await _api.obtener('/api/v1/personal');
      padron.assignAll(
        (datos as List).map((p) => Persona.fromJson(p as Map<String, dynamic>)),
      );
      return padron;
    } finally {
      cargando.value = false;
    }
  }

  /// Encargados de laboratorio, acotados a una dependencia si se indica.
  ///
  /// El personal del CSBQR no tiene dependencia propia porque atiende todos
  /// los laboratorios, así que nunca se filtra fuera.
  List<Persona> encargados({String? dependencia}) =>
      _filtrar((p) => p.esEncargado, dependencia);

  /// Quien elabora la declaración: personal del CSBQR.
  List<Persona> elaboradores() => padron.where((p) => p.esCsbqr).toList();

  /// Quien generó el residuo: docentes, tesistas y personal del laboratorio.
  List<Persona> generadores({String? dependencia}) =>
      _filtrar((p) => p.esGenerador, dependencia);

  List<Persona> _filtrar(bool Function(Persona) criterio, String? dependencia) {
    return padron.where((persona) {
      if (!criterio(persona)) return false;
      if (dependencia == null || persona.dependencia == null) return true;
      return persona.dependencia == dependencia;
    }).toList();
  }

  /// Da de alta a alguien que no estaba y lo devuelve ya en el padrón.
  ///
  /// Si el nombre resulta ser una variante de alguien que ya está —"Javier
  /// Quino" de "Javier Quino Favero"—, el backend devuelve a esa persona en
  /// lugar de crear una nueva, y aquí simplemente se refresca la lista.
  Future<Persona> darDeAlta({
    required String nombre,
    String? dependencia,
    bool esEncargado = false,
    bool esCsbqr = false,
    bool esGenerador = true,
  }) async {
    final datos = await _api.publicar('/api/v1/personal', cuerpo: {
      'nombre': nombre,
      if (dependencia != null) 'dependencia': dependencia,
      'es_encargado': esEncargado,
      'es_csbqr': esCsbqr,
      'es_generador': esGenerador,
    });

    final persona = Persona.fromJson(datos as Map<String, dynamic>);
    final existente = padron.indexWhere((p) => p.id == persona.id);
    if (existente >= 0) {
      padron[existente] = persona;
    } else {
      padron.add(persona);
    }
    return persona;
  }
}
