import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/waste_models.dart';

class ApiService {
  // Configure with: flutter run --dart-define=CLARA_API_URL=http://10.0.2.2:8000
  static const String baseUrl = String.fromEnvironment(
    'CLARA_API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Endpoint POST /api/v1/clasificar
  static Future<ResultadoClasificacion> clasificarResiduo(EntradaResiduo entrada) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/clasificar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(entrada.toJson()),
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return ResultadoClasificacion.fromJson(body['data']);
    }
    throw StateError(body['message'] ?? 'El backend rechazó la clasificación');
  }

  /// Endpoint POST /api/v1/acopio/verificar
  static Future<ResultadoCompatibilidad> verificarAcopio(List<String> grupos) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/acopio/verificar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(grupos),
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return ResultadoCompatibilidad.fromJson(body['data']);
    }
    throw StateError(body['message'] ?? 'El backend rechazó la verificación');
  }

  /// Endpoint POST /api/v1/registros — abre la cabecera de una visita.
  ///
  /// Contra el código devuelto se declaran todos los residuos encontrados, sin
  /// repetir dependencia, laboratorio ni responsable en cada envase.
  static Future<Registro> abrirRegistro({
    required String dependencia,
    required String laboratorio,
    required String responsableEncargado,
    required String fecha,
    String? elaboradoPor,
    String? telefonoContacto,
    String? comentariosGenerales,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/registros'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'dependencia': dependencia,
        'laboratorio': laboratorio,
        'responsable_encargado': responsableEncargado,
        'fecha': fecha,
        if (elaboradoPor != null) 'elaborado_por': elaboradoPor,
        if (telefonoContacto != null) 'telefono_contacto': telefonoContacto,
        if (comentariosGenerales != null) 'comentarios_generales': comentariosGenerales,
      }),
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return Registro.fromJson(body['data']);
    }
    throw StateError(body['message'] ?? 'El backend rechazó la apertura del registro');
  }

  /// Endpoint GET /api/v1/registros/{id} — cabecera con todos sus residuos.
  static Future<Registro> obtenerRegistro(String idRegistro) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/registros/$idRegistro'),
      headers: {'Content-Type': 'application/json'},
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return Registro.fromJson(body['data']);
    }
    throw StateError(body['detail'] ?? body['message'] ?? 'No se pudo obtener el registro');
  }

  /// Endpoint POST /api/v1/registros/{id}/residuos — declara un envase.
  ///
  /// Solo viajan los datos propios del residuo: la cabecera ya la aporta el
  /// registro.
  static Future<ResultadoClasificacion> declararResiduo(
    String idRegistro,
    EntradaResiduo entrada,
  ) async {
    final cuerpo = entrada.toJson()
      ..remove('dependencia')
      ..remove('laboratorio');

    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/registros/$idRegistro/residuos'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(cuerpo),
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return ResultadoClasificacion.fromJson(body['data']);
    }
    throw StateError(body['detail'] ?? body['message'] ?? 'El backend rechazó la declaración');
  }

  /// Endpoint GET /api/v1/declaraciones con los filtros de la RF-08.
  ///
  /// El punto de acopio debe evaluarse contra los residuos realmente
  /// declarados, no contra un catálogo escrito en la app.
  static Future<List<DeclaracionResumen>> obtenerDeclaraciones({
    int? month,
    int? year,
    String? laboratorio,
    String? categoriaId,
    String? estado,
    bool? escalarCsbqr,
    int limit = 100,
    int offset = 0,
  }) async {
    final parametros = <String, String>{
      'limit': '$limit',
      'offset': '$offset',
      if (month != null) 'month': '$month',
      if (year != null) 'year': '$year',
      if (laboratorio != null) 'laboratorio': laboratorio,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (estado != null) 'estado': estado,
      if (escalarCsbqr != null) 'escalar_csbqr': '$escalarCsbqr',
    };

    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/declaraciones').replace(queryParameters: parametros),
      headers: {'Content-Type': 'application/json'},
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return (body['data'] as List)
          .map((registro) => DeclaracionResumen.fromJson(registro))
          .toList();
    }
    throw StateError(body['message'] ?? 'No se pudieron obtener las declaraciones');
  }

  /// Endpoint POST /api/v1/declaraciones/{id}/estado
  ///
  /// Devuelve 409 si el ciclo de vida no contempla la transición pedida.
  static Future<String> cambiarEstado(
    String idResiduo,
    String estadoDestino,
    String registradoPor, {
    String? laboratorioDestino,
    String? observacion,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/declaraciones/$idResiduo/estado'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'estado_destino': estadoDestino,
        'registrado_por': registradoPor,
        if (laboratorioDestino != null) 'laboratorio_destino': laboratorioDestino,
        if (observacion != null) 'observacion': observacion,
      }),
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return body['data']['estado'] as String;
    }
    throw StateError(body['detail'] ?? body['message'] ?? 'El backend rechazó el cambio de estado');
  }

  /// Endpoint GET /api/v1/declaraciones/{id}/kardex
  static Future<List<MovimientoKardex>> obtenerKardex(String idResiduo) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/declaraciones/$idResiduo/kardex'),
      headers: {'Content-Type': 'application/json'},
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300 && body['success'] == true && body['data'] != null) {
      return (body['data']['movimientos'] as List)
          .map((registro) => MovimientoKardex.fromJson(registro))
          .toList();
    }
    throw StateError(body['message'] ?? 'No se pudo obtener el kardex del residuo');
  }
}
