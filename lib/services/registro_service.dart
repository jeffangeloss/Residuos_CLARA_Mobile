import 'dart:io';

import '../models/kardex.dart';
import '../models/registro.dart';
import '../models/residuo.dart';
import 'api_client.dart';

/// Todo lo que la app hace contra un registro y sus residuos.
///
/// Un solo servicio porque es un solo flujo: abrir la visita, declarar envases
/// contra ella, revisar la propuesta y consultar el resultado. Partirlo
/// obligaría a las pantallas a coser tres dependencias para una sola tarea.
class RegistroService {
  RegistroService({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// Abre la cabecera de una visita.
  ///
  /// Contra el código devuelto se declaran después todos los residuos, sin
  /// esperar el correo con el identificador para pegarlo en cada envase.
  Future<Registro> abrirVisita({
    required String dependencia,
    required String laboratorio,
    required String responsableEncargado,
    required String fecha,
    String? elaboradoPor,
    String? telefonoContacto,
    String? comentariosGenerales,
  }) async {
    final datos = await _api.publicar('/api/v1/registros', cuerpo: {
      'dependencia': dependencia,
      'laboratorio': laboratorio,
      'responsable_encargado': responsableEncargado,
      'fecha': fecha,
      if (elaboradoPor != null && elaboradoPor.isNotEmpty) 'elaborado_por': elaboradoPor,
      if (telefonoContacto != null && telefonoContacto.isNotEmpty)
        'telefono_contacto': telefonoContacto,
      if (comentariosGenerales != null && comentariosGenerales.isNotEmpty)
        'comentarios_generales': comentariosGenerales,
    });
    return Registro.fromJson(datos as Map<String, dynamic>);
  }

  /// Cabecera de la visita con todos sus residuos declarados.
  Future<Registro> obtenerVisita(String idRegistro) async {
    final datos = await _api.obtener('/api/v1/registros/$idRegistro');
    return Registro.fromJson(datos as Map<String, dynamic>);
  }

  /// Historial de visitas, de la más reciente a la más antigua.
  Future<List<Registro>> listarVisitas({String? laboratorio, int limite = 50}) async {
    final datos = await _api.obtener('/api/v1/registros', consulta: {
      'limit': '$limite',
      if (laboratorio != null) 'laboratorio': laboratorio,
    });
    return (datos as List).map((r) => Registro.fromJson(r as Map<String, dynamic>)).toList();
  }

  /// Declara un envase dentro de una visita ya abierta.
  ///
  /// Devuelve el resultado del clasificador, que es una **propuesta**: la
  /// pantalla siguiente la presenta para que una persona la confirme o la
  /// corrija, no como un veredicto.
  Future<Map<String, dynamic>> declararResiduo(
    String idRegistro, {
    required String actividad,
    required String origen,
    required String responsable,
    required String descripcion,
    required String estadoFisico,
    required double pesoBrutoG,
    required double taraG,
    List<String> insumos = const [],
    String? fecha,
    double? ph,
    String? fotoUrl,
    String? tipoEnvase,
    double? anchoCm,
    double? altoCm,
    double? profundidadCm,
    bool esPunzocortante = false,
    bool esBiologico = false,
    bool esAerosol = false,
    bool esEnvaseVacio = false,
    bool desconocido = false,
  }) async {
    final datos = await _api.publicar(
      '/api/v1/registros/$idRegistro/residuos',
      cuerpo: {
        'actividad': actividad,
        'origen': origen,
        'responsable': responsable,
        'descripcion': descripcion,
        'estado_fisico': estadoFisico,
        'peso_bruto_g': pesoBrutoG,
        'tara_g': taraG,
        'insumos': insumos,
        if (fecha != null) 'fecha': fecha,
        if (ph != null) 'ph': ph,
        if (fotoUrl != null) 'foto_url': fotoUrl,
        if (tipoEnvase != null) 'tipo_envase': tipoEnvase,
        if (anchoCm != null) 'ancho_cm': anchoCm,
        if (altoCm != null) 'alto_cm': altoCm,
        if (profundidadCm != null) 'profundidad_cm': profundidadCm,
        'es_punzocortante': esPunzocortante,
        'es_biologico': esBiologico,
        'es_aerosol': esAerosol,
        'es_envase_vacio': esEnvaseVacio,
        'desconocido': desconocido,
      },
    );
    return datos as Map<String, dynamic>;
  }

  /// Acepta la propuesta del clasificador tal como está.
  Future<Residuo> aceptarPropuesta(String idResiduo, String confirmadaPor) =>
      _revisarPropuesta(idResiduo, {
        'decision': 'aceptada',
        'confirmada_por': confirmadaPor,
      });

  /// Corrige la categoría propuesta. La propuesta original no se pierde.
  Future<Residuo> corregirCategoria(
    String idResiduo, {
    required String categoriaId,
    required String confirmadaPor,
    String? motivo,
  }) =>
      _revisarPropuesta(idResiduo, {
        'decision': 'corregida',
        'categoria_id': categoriaId,
        'confirmada_por': confirmadaPor,
        if (motivo != null && motivo.isNotEmpty) 'motivo': motivo,
      });

  Future<Residuo> _revisarPropuesta(String idResiduo, Map<String, dynamic> cuerpo) async {
    final datos = await _api.publicar(
      '/api/v1/declaraciones/$idResiduo/categoria',
      cuerpo: cuerpo,
    );
    return Residuo.fromJson(datos as Map<String, dynamic>);
  }

  /// Historial de residuos declarados, con los filtros de la RF-08.
  Future<List<Residuo>> listarResiduos({
    int? mes,
    int? anio,
    String? laboratorio,
    String? estado,
    int limite = 100,
  }) async {
    final datos = await _api.obtener('/api/v1/declaraciones', consulta: {
      'limit': '$limite',
      if (mes != null) 'month': '$mes',
      if (anio != null) 'year': '$anio',
      if (laboratorio != null) 'laboratorio': laboratorio,
      if (estado != null) 'estado': estado,
    });
    return (datos as List).map((r) => Residuo.fromJson(r as Map<String, dynamic>)).toList();
  }

  /// Traza de custodia de un residuo.
  Future<List<MovimientoKardex>> kardexDe(String idResiduo) async {
    final datos = await _api.obtener('/api/v1/declaraciones/$idResiduo/kardex');
    final movimientos = (datos as Map<String, dynamic>)['movimientos'] as List;
    return movimientos
        .map((m) => MovimientoKardex.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  /// Avanza el ciclo de vida del residuo. Devuelve el estado resultante.
  Future<String> cambiarEstado(
    String idResiduo,
    String estadoDestino,
    String registradoPor, {
    String? observacion,
  }) async {
    final datos = await _api.publicar(
      '/api/v1/declaraciones/$idResiduo/estado',
      cuerpo: {
        'estado_destino': estadoDestino,
        'registrado_por': registradoPor,
        if (observacion != null) 'observacion': observacion,
      },
    );
    return (datos as Map<String, dynamic>)['estado'] as String;
  }

  /// Evalúa compatibilidad de un conjunto de grupos en el punto de acopio.
  Future<Compatibilidad> verificarAcopio(List<String> grupos) async {
    final datos = await _api.publicar('/api/v1/acopio/verificar', cuerpo: grupos);
    return Compatibilidad.fromJson(datos as Map<String, dynamic>);
  }

  /// Sube la foto del envase y devuelve la URL con la que referenciarla.
  Future<String> subirFoto(File archivo) async {
    final datos = await _api.subirArchivo('/api/v1/fotos', archivo);
    return (datos as Map<String, dynamic>)['foto_url'] as String;
  }

  /// URL absoluta de la etiqueta PDF, para abrirla o imprimirla.
  String urlEtiqueta(String idResiduo) =>
      '${ApiClient.baseUrl}/api/v1/etiqueta/$idResiduo/pdf';

  /// URL absoluta de una foto ya almacenada.
  String urlAbsoluta(String rutaFoto) =>
      rutaFoto.startsWith('http') ? rutaFoto : '${ApiClient.baseUrl}$rutaFoto';
}
