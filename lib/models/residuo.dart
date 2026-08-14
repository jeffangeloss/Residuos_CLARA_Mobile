/// Un residuo declarado, tal como lo devuelve el backend.
///
/// Es el mismo objeto que sirven `GET /registros/{id}`, `GET /declaraciones` y
/// `POST /declaraciones/{id}/categoria`, así que la app tiene una sola forma
/// de leer un residuo en todas sus pantallas.
class Residuo {
  const Residuo({
    required this.idResiduo,
    required this.descripcion,
    required this.nombreNormalizado,
    required this.categoriaId,
    required this.categoriaNombre,
    required this.grupoCompatibilidad,
    required this.confianza,
    required this.estado,
    required this.cantidad,
    required this.unidad,
    required this.fecha,
    required this.insumos,
    required this.observaciones,
    required this.pictogramas,
    required this.escalarCsbqr,
    required this.clasificacionConfirmada,
    required this.clasificacionCorregida,
    this.codigoFormato,
    this.idRegistro,
    this.actividad,
    this.origen,
    this.responsable,
    this.laboratorio,
    this.dependencia,
    this.estadoFisico,
    this.ph,
    this.fotoUrl,
    this.tipoEnvase,
    this.anchoCm,
    this.altoCm,
    this.profundidadCm,
    this.envaseRecomendado,
    this.noMezclarCon,
    this.narrativa,
    this.claseSunat,
    this.claseBasilea,
    this.categoriaPropuestaId,
    this.categoriaPropuestaNombre,
    this.confirmadaPor,
    this.pesoBrutoG,
    this.taraG,
    this.pesoNetoG,
  });

  /// Identificador técnico único, formato `DDMMAAAAnnnnnn-XXXX`.
  final String idResiduo;

  /// "Código" legible del formato, `DDMMAAAA-ESTADO-NNN`. No es único a nivel
  /// global: se numera dentro de cada registro.
  final String? codigoFormato;

  final String? idRegistro;
  final String descripcion;
  final String nombreNormalizado;
  final String? actividad;
  final String? origen;
  final String? responsable;
  final String? laboratorio;
  final String? dependencia;
  final String fecha;

  final String categoriaId;
  final String categoriaNombre;
  final String grupoCompatibilidad;
  final String? claseSunat;
  final String? claseBasilea;
  final String? envaseRecomendado;
  final String? noMezclarCon;
  final String? narrativa;
  final String confianza;
  final String estado;
  final bool escalarCsbqr;

  /// Instrucciones de manejo y avisos que emite el clasificador. La app las
  /// muestra: son parte del resultado, no adorno.
  final List<String> observaciones;
  final List<String> insumos;
  final List<String> pictogramas;

  /// Qué propuso el sistema, aparte de qué quedó vigente.
  final String? categoriaPropuestaId;
  final String? categoriaPropuestaNombre;
  final bool clasificacionConfirmada;
  final bool clasificacionCorregida;
  final String? confirmadaPor;

  final double cantidad;
  final String unidad;
  final double? pesoBrutoG;
  final double? taraG;
  final double? pesoNetoG;
  final String? estadoFisico;
  final double? ph;

  final String? fotoUrl;
  final String? tipoEnvase;
  final double? anchoCm;
  final double? altoCm;
  final double? profundidadCm;

  /// Nadie ha revisado todavía la propuesta del sistema.
  bool get pendienteDeRevision => !clasificacionConfirmada;

  List<String> get incompatibilidades => (noMezclarCon ?? '')
      .split(RegExp(r'[,;·]'))
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  String get dimensiones {
    if (anchoCm == null || altoCm == null || profundidadCm == null) return '—';
    return '${_medida(anchoCm!)} × ${_medida(altoCm!)} × ${_medida(profundidadCm!)} cm';
  }

  static String _medida(double valor) =>
      valor == valor.roundToDouble() ? valor.toStringAsFixed(0) : valor.toStringAsFixed(1);

  static double? _decimal(Object? valor) =>
      valor == null ? null : (valor as num).toDouble();

  factory Residuo.fromJson(Map<String, dynamic> json) => Residuo(
        idResiduo: json['id_residuo'] as String,
        codigoFormato: json['codigo_formato'] as String?,
        idRegistro: json['id_registro'] as String?,
        descripcion: json['descripcion'] as String? ?? '',
        nombreNormalizado: json['nombre_normalizado'] as String? ?? '',
        actividad: json['actividad'] as String?,
        origen: json['origen'] as String?,
        responsable: json['responsable'] as String?,
        laboratorio: json['laboratorio'] as String?,
        dependencia: json['dependencia'] as String?,
        fecha: json['fecha'] as String? ?? '',
        categoriaId: json['categoria_id'] as String? ?? '',
        categoriaNombre: json['categoria_nombre'] as String? ?? '',
        grupoCompatibilidad: json['grupo_compatibilidad'] as String? ?? 'AISLAR',
        claseSunat: json['clase_sunat'] as String?,
        claseBasilea: json['clase_basilea'] as String?,
        envaseRecomendado: json['envase_recomendado'] as String?,
        noMezclarCon: json['no_mezclar_con'] as String?,
        narrativa: json['narrativa'] as String?,
        confianza: json['confianza'] as String? ?? 'Bajo',
        estado: json['estado'] as String? ?? 'GENERADO',
        escalarCsbqr: json['escalar_csbqr'] as bool? ?? false,
        observaciones: (json['observaciones'] as List? ?? []).cast<String>(),
        insumos: (json['insumos'] as List? ?? []).cast<String>(),
        pictogramas: (json['pictogramas_ghs'] as List? ?? []).cast<String>(),
        categoriaPropuestaId: json['categoria_propuesta_id'] as String?,
        categoriaPropuestaNombre: json['categoria_propuesta_nombre'] as String?,
        clasificacionConfirmada: json['clasificacion_confirmada'] as bool? ?? false,
        clasificacionCorregida: json['clasificacion_corregida'] as bool? ?? false,
        confirmadaPor: json['confirmada_por'] as String?,
        cantidad: _decimal(json['cantidad']) ?? 0,
        unidad: json['unidad'] as String? ?? 'Kg',
        pesoBrutoG: _decimal(json['peso_bruto_g']),
        taraG: _decimal(json['tara_g']),
        pesoNetoG: _decimal(json['peso_neto_g']),
        estadoFisico: json['estado_fisico'] as String?,
        ph: _decimal(json['ph']),
        fotoUrl: json['foto_url'] as String?,
        tipoEnvase: json['tipo_envase'] as String?,
        anchoCm: _decimal(json['ancho_cm']),
        altoCm: _decimal(json['alto_cm']),
        profundidadCm: _decimal(json['profundidad_cm']),
      );

  /// Construye un residuo a partir del resultado de clasificar.
  ///
  /// `POST /registros/{id}/residuos` devuelve el resultado del clasificador,
  /// que trae menos campos que la consulta posterior. Los que faltan se
  /// completan con lo que la app acaba de enviar, porque son suyos.
  factory Residuo.desdeResultado(
    Map<String, dynamic> resultado, {
    required String idRegistro,
    String? actividad,
    String? origen,
    String? responsable,
    String? laboratorio,
    String? estadoFisico,
    String? tipoEnvase,
    String? fotoUrl,
    double? ph,
    double? anchoCm,
    double? altoCm,
    double? profundidadCm,
    List<String> insumos = const [],
    String fecha = '',
  }) {
    final categoriaId = resultado['categoria_id'] as String? ?? '';
    return Residuo(
      idResiduo: resultado['id_residuo'] as String,
      idRegistro: idRegistro,
      descripcion: resultado['nombre_normalizado'] as String? ?? '',
      nombreNormalizado: resultado['nombre_normalizado'] as String? ?? '',
      actividad: actividad,
      origen: origen,
      responsable: responsable,
      laboratorio: laboratorio,
      fecha: fecha,
      categoriaId: categoriaId,
      categoriaNombre: resultado['categoria_nombre'] as String? ?? '',
      grupoCompatibilidad: resultado['grupo_compatibilidad'] as String? ?? 'AISLAR',
      claseSunat: resultado['clase_declaracion_sunat'] as String?,
      claseBasilea: resultado['clase_basilea'] as String?,
      envaseRecomendado: resultado['envase_recomendado'] as String?,
      noMezclarCon: (resultado['no_mezclar_con'] as List? ?? []).join(', '),
      narrativa: resultado['narrativa'] as String?,
      confianza: resultado['confianza'] as String? ?? 'Bajo',
      estado: (resultado['escalar_csbqr'] as bool? ?? false) ? 'EN_EVALUACION' : 'GENERADO',
      escalarCsbqr: resultado['escalar_csbqr'] as bool? ?? false,
      observaciones: (resultado['observaciones'] as List? ?? []).cast<String>(),
      insumos: insumos,
      pictogramas: (resultado['pictogramas_ghs'] as List? ?? []).cast<String>(),
      categoriaPropuestaId: categoriaId,
      categoriaPropuestaNombre: resultado['categoria_nombre'] as String?,
      clasificacionConfirmada: false,
      clasificacionCorregida: false,
      cantidad: _decimal(resultado['cantidad']) ?? 0,
      unidad: resultado['unidad'] as String? ?? 'Kg',
      pesoBrutoG: _decimal(resultado['peso_bruto_g']),
      taraG: _decimal(resultado['tara_g']),
      pesoNetoG: _decimal(resultado['peso_neto_g']),
      estadoFisico: estadoFisico,
      ph: ph,
      fotoUrl: fotoUrl,
      tipoEnvase: tipoEnvase,
      anchoCm: anchoCm,
      altoCm: altoCm,
      profundidadCm: profundidadCm,
    );
  }
}
