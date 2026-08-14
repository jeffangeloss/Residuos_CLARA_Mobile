import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Error devuelto por la API con su mensaje en castellano.
///
/// El backend responde siempre con el mismo sobre —`success`, `message`,
/// `data`, `error`— salvo cuando FastAPI valida la entrada, que devuelve
/// `detail`. Esta clase unifica los dos casos para que las pantallas tengan
/// un solo tipo de error del que sacar el texto que enseñan.
class ApiException implements Exception {
  ApiException(this.codigoHttp, this.mensaje, {this.detalle});

  final int codigoHttp;
  final String mensaje;
  final Object? detalle;

  /// El servidor está, pero sus datos maestros no coinciden con la ontología.
  bool get esDatoMaestroFaltante => codigoHttp == 503;

  /// El ciclo de vida no permite lo que se pidió.
  bool get esConflicto => codigoHttp == 409;

  @override
  String toString() => mensaje;
}

/// Cliente HTTP único contra la API de CLARA+.
///
/// Concentra la URL base, los tiempos de espera y la lectura del sobre de
/// respuesta. Antes cada llamada repetía las tres cosas, y el móvil llegó a
/// presentar como resultado oficial un cálculo local hecho al fallar la red.
class ApiClient {
  ApiClient({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  /// Configurable en el arranque:
  /// `flutter run --dart-define=CLARA_API_URL=http://10.0.2.2:8000`
  ///
  /// El valor por omisión es la dirección con la que el emulador de Android ve
  /// al equipo anfitrión. Para el simulador de iOS, `http://127.0.0.1:8000`;
  /// para un teléfono físico, la IP del equipo en la red local.
  static const String baseUrl = String.fromEnvironment(
    'CLARA_API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const Duration _espera = Duration(seconds: 15);
  static const Map<String, String> _cabeceras = {'Content-Type': 'application/json'};

  Uri _uri(String ruta, [Map<String, String>? consulta]) =>
      Uri.parse('$baseUrl$ruta').replace(queryParameters: consulta);

  Future<dynamic> obtener(String ruta, {Map<String, String>? consulta}) =>
      _enviar(() => _cliente.get(_uri(ruta, consulta), headers: _cabeceras));

  Future<dynamic> publicar(String ruta, {Object? cuerpo}) => _enviar(
        () => _cliente.post(
          _uri(ruta),
          headers: _cabeceras,
          body: jsonEncode(cuerpo ?? const {}),
        ),
      );

  /// Sube un archivo con `multipart/form-data`. Se usa para la foto del envase.
  Future<dynamic> subirArchivo(String ruta, File archivo, {String campo = 'archivo'}) async {
    final peticion = http.MultipartRequest('POST', _uri(ruta))
      ..files.add(await http.MultipartFile.fromPath(campo, archivo.path));

    return _enviar(() async {
      final respuesta = await _cliente.send(peticion).timeout(_espera);
      return http.Response.fromStream(respuesta);
    });
  }

  /// Ejecuta la petición y devuelve el `data` del sobre, o lanza [ApiException].
  Future<dynamic> _enviar(Future<http.Response> Function() peticion) async {
    final http.Response respuesta;
    try {
      respuesta = await peticion().timeout(_espera);
    } on SocketException {
      throw ApiException(
        0,
        'No se pudo contactar con el servidor de CLARA+. Revise la conexión y '
        'la dirección configurada ($baseUrl).',
      );
    } on HttpException catch (error) {
      throw ApiException(0, 'Fallo de red: ${error.message}');
    } catch (error) {
      throw ApiException(0, 'La petición no llegó a completarse: $error');
    }

    final Map<String, dynamic> cuerpo;
    try {
      cuerpo = jsonDecode(respuesta.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        respuesta.statusCode,
        'El servidor respondió algo que no es JSON (${respuesta.statusCode}).',
      );
    }

    final correcta = respuesta.statusCode >= 200 && respuesta.statusCode < 300;
    if (correcta && cuerpo['success'] == true) {
      return cuerpo['data'];
    }

    throw ApiException(
      respuesta.statusCode,
      _mensajeDeError(cuerpo, respuesta.statusCode),
      detalle: cuerpo['error'],
    );
  }

  /// FastAPI devuelve `detail`; el sobre propio devuelve `message`. Y cuando
  /// `detail` es la lista de errores de Pydantic, se arma un texto legible en
  /// lugar de enseñar la estructura interna.
  static String _mensajeDeError(Map<String, dynamic> cuerpo, int codigo) {
    final detalle = cuerpo['detail'];
    if (detalle is String && detalle.isNotEmpty) return detalle;

    if (detalle is List && detalle.isNotEmpty) {
      final motivos = detalle
          .whereType<Map>()
          .map((e) => e['msg']?.toString())
          .whereType<String>()
          .map((m) => m.replaceFirst('Value error, ', ''))
          .toList();
      if (motivos.isNotEmpty) return motivos.join('. ');
    }

    final mensaje = cuerpo['message'];
    if (mensaje is String && mensaje.isNotEmpty) return mensaje;

    return 'El servidor rechazó la operación (HTTP $codigo).';
  }
}
