class EntradaResiduo {
  final String dependencia;
  final String laboratorio;
  final String actividad;
  final String origen;
  final String responsable;
  final String fecha;
  final String descripcion;
  final List<String> insumos;
  final String estadoFisico;
  /// Modo pesaje: peso bruto en gramos. El backend resta la tara.
  /// Modo declaración directa: se omite y se indican [cantidad] y [unidad].
  final double? pesoBrutoG;
  final double taraG;
  /// El formato oficial acepta Kg y L; 277 registros históricos usan litros.
  final double? cantidad;
  final String unidad;
  final double? ph;
  final bool esPunzocortante;
  final bool esBiologico;
  final bool esAerosol;
  final bool esEnvaseVacio;
  final bool desconocido;

  EntradaResiduo({
    required this.dependencia,
    required this.laboratorio,
    required this.actividad,
    this.origen = "Académico",
    required this.responsable,
    required this.fecha,
    required this.descripcion,
    required this.insumos,
    this.estadoFisico = "Líquido",
    this.pesoBrutoG,
    this.taraG = 0,
    this.cantidad,
    this.unidad = "Kg",
    this.ph,
    this.esPunzocortante = false,
    this.esBiologico = false,
    this.esAerosol = false,
    this.esEnvaseVacio = false,
    this.desconocido = false,
  });

  /// Solo tiene sentido en modo pesaje.
  double? get pesoNetoG =>
      pesoBrutoG == null ? null : (pesoBrutoG! - taraG).clamp(0, double.infinity);
  double? get cantidadCalculada =>
      pesoNetoG == null ? cantidad : pesoNetoG! / 1000.0;

  Map<String, dynamic> toJson() {
    return {
      "dependencia": dependencia,
      "laboratorio": laboratorio,
      "actividad": actividad,
      "origen": origen,
      "responsable": responsable,
      "fecha": fecha,
      "descripcion": descripcion,
      "insumos": insumos,
      "estado_fisico": estadoFisico,
      if (pesoBrutoG != null) "peso_bruto_g": pesoBrutoG,
      "tara_g": taraG,
      if (cantidad != null) "cantidad": cantidad,
      if (cantidad != null) "unidad": unidad,
      if (ph != null) "ph": ph,
      "es_punzocortante": esPunzocortante,
      "es_biologico": esBiologico,
      "es_aerosol": esAerosol,
      "es_envase_vacio": esEnvaseVacio,
      "desconocido": desconocido,
    };
  }
}

class ResultadoClasificacion {
  final String idResiduo;
  final String nombreNormalizado;
  final String categoriaId;
  final String categoriaNombre;
  final String caracteristicaPrincipal;
  final String claseDeclaracionSunat;
  final String claseBasilea;
  final String grupoCompatibilidad;
  final List<String> noMezclarCon;
  final String envaseRecomendado;
  final double cantidad;
  final String unidad;
  final String modoMedicion;
  final double? pesoNetoG;
  final String confianza;
  final List<String> observaciones;
  final List<String> pictogramasGhs;
  final bool escalarCsbqr;
  final String narrativa;

  ResultadoClasificacion({
    required this.idResiduo,
    required this.nombreNormalizado,
    required this.categoriaId,
    required this.categoriaNombre,
    required this.caracteristicaPrincipal,
    required this.claseDeclaracionSunat,
    required this.claseBasilea,
    required this.grupoCompatibilidad,
    required this.noMezclarCon,
    required this.envaseRecomendado,
    required this.cantidad,
    required this.unidad,
    required this.modoMedicion,
    this.pesoNetoG,
    required this.confianza,
    required this.observaciones,
    required this.pictogramasGhs,
    required this.escalarCsbqr,
    required this.narrativa,
  });

  factory ResultadoClasificacion.fromJson(Map<String, dynamic> json) {
    return ResultadoClasificacion(
      idResiduo: json['id_residuo'] ?? 'RES-001',
      nombreNormalizado: json['nombre_normalizado'] ?? 'Residuo Químico',
      categoriaId: json['categoria_id'] ?? 'desconocido',
      categoriaNombre: json['categoria_nombre'] ?? 'No Identificado',
      caracteristicaPrincipal: json['caracteristica_principal'] ?? 'Tóxico',
      claseDeclaracionSunat: json['clase_declaracion_sunat'] ?? 'Sustancias tóxicas',
      claseBasilea: json['clase_basilea'] ?? 'H11',
      grupoCompatibilidad: json['grupo_compatibilidad'] ?? 'AISLAR',
      noMezclarCon: List<String>.from(json['no_mezclar_con'] ?? []),
      envaseRecomendado: json['envase_recomendado'] ?? 'Frasco hermético',
      cantidad: (json['cantidad'] ?? 0.0).toDouble(),
      unidad: json['unidad'] ?? 'Kg',
      modoMedicion: json['modo_medicion'] ?? 'pesaje',
      pesoNetoG: (json['peso_neto_g'] as num?)?.toDouble(),
      confianza: json['confianza'] ?? 'Bajo',
      observaciones: List<String>.from(json['observaciones'] ?? []),
      pictogramasGhs: List<String>.from(json['pictogramas_ghs'] ?? []),
      escalarCsbqr: json['escalar_csbqr'] ?? false,
      narrativa: json['narrativa'] ?? 'Residuo catalogado en laboratorio.',
    );
  }
}

/// Cabecera de una visita de declaración.
///
/// Agrupa los residuos declarados juntos. Es lo que sustituye al circuito de
/// dos formularios encadenados: la cabecera se llena una vez y contra ella se
/// declaran todos los envases, sin volver al correo a copiar un código.
class Registro {
  final String idRegistro;
  final String? dependencia;
  final String? laboratorio;
  final String responsableEncargado;
  final String? elaboradoPor;
  final String fecha;
  final String? telefonoContacto;
  final String? comentariosGenerales;
  final int totalResiduos;
  final List<DeclaracionResumen> residuos;

  Registro({
    required this.idRegistro,
    this.dependencia,
    this.laboratorio,
    required this.responsableEncargado,
    this.elaboradoPor,
    required this.fecha,
    this.telefonoContacto,
    this.comentariosGenerales,
    required this.totalResiduos,
    this.residuos = const [],
  });

  factory Registro.fromJson(Map<String, dynamic> json) {
    return Registro(
      idRegistro: json['id_registro'] ?? '',
      dependencia: json['dependencia'],
      laboratorio: json['laboratorio'],
      responsableEncargado: json['responsable_encargado'] ?? '',
      elaboradoPor: json['elaborado_por'],
      fecha: json['fecha'] ?? '',
      telefonoContacto: json['telefono_contacto'],
      comentariosGenerales: json['comentarios_generales'],
      totalResiduos: json['total_residuos'] ?? 0,
      residuos: json['residuos'] == null
          ? const []
          : (json['residuos'] as List)
              .map((r) => DeclaracionResumen.fromJson(r))
              .toList(),
    );
  }
}

/// Declaración ya persistida en el backend, tal como la devuelve
/// GET /api/v1/declaraciones.
class DeclaracionResumen {
  final String idResiduo;
  /// Código legible del formato oficial (DDMMAAAA-ESTADO-NNN).
  final String? codigoFormato;
  final String? idRegistro;
  final String? laboratorio;
  final String? nombreNormalizado;
  final String? descripcion;
  final String? categoriaNombre;
  final String grupoCompatibilidad;
  final double cantidad;
  final String unidad;
  final String? fecha;
  final String? confianza;
  final String estado;
  final bool escalarCsbqr;
  final List<String> observaciones;

  DeclaracionResumen({
    required this.idResiduo,
    this.codigoFormato,
    this.idRegistro,
    this.laboratorio,
    this.nombreNormalizado,
    this.descripcion,
    this.categoriaNombre,
    required this.grupoCompatibilidad,
    required this.cantidad,
    this.unidad = "Kg",
    this.fecha,
    this.confianza,
    required this.estado,
    required this.escalarCsbqr,
    required this.observaciones,
  });

  /// Texto para listas: nombre normalizado del residuo y su grupo químico.
  String get etiqueta {
    final nombre = nombreNormalizado ?? descripcion ?? categoriaNombre ?? idResiduo;
    return "$nombre (Grupo: $grupoCompatibilidad)";
  }

  factory DeclaracionResumen.fromJson(Map<String, dynamic> json) {
    return DeclaracionResumen(
      idResiduo: json['id_residuo'] ?? '',
      codigoFormato: json['codigo_formato'],
      idRegistro: json['id_registro'],
      laboratorio: json['laboratorio'],
      nombreNormalizado: json['nombre_normalizado'],
      descripcion: json['descripcion'],
      categoriaNombre: json['categoria_nombre'],
      grupoCompatibilidad: json['grupo_compatibilidad'] ?? 'AISLAR',
      cantidad: (json['cantidad'] ?? 0.0).toDouble(),
      unidad: json['unidad'] ?? 'Kg',
      fecha: json['fecha'],
      confianza: json['confianza'],
      estado: json['estado'] ?? 'GENERADO',
      escalarCsbqr: json['escalar_csbqr'] ?? false,
      observaciones: List<String>.from(json['observaciones'] ?? []),
    );
  }
}

/// Movimiento de la traza de custodia del residuo.
class MovimientoKardex {
  final String tipoMovimiento;
  final String motivo;
  final double cantidadG;
  final String? laboratorioOrigen;
  final String? laboratorioDestino;
  final String registradoPor;
  final String registradoEn;
  final String? observacion;

  MovimientoKardex({
    required this.tipoMovimiento,
    required this.motivo,
    required this.cantidadG,
    this.laboratorioOrigen,
    this.laboratorioDestino,
    required this.registradoPor,
    required this.registradoEn,
    this.observacion,
  });

  factory MovimientoKardex.fromJson(Map<String, dynamic> json) {
    return MovimientoKardex(
      tipoMovimiento: json['tipo_movimiento'] ?? 'AJUSTE',
      motivo: json['motivo'] ?? 'correccion',
      cantidadG: (json['cantidad_g'] ?? 0.0).toDouble(),
      laboratorioOrigen: json['laboratorio_origen'],
      laboratorioDestino: json['laboratorio_destino'],
      registradoPor: json['registrado_por'] ?? '',
      registradoEn: json['registrado_en'] ?? '',
      observacion: json['observacion'],
    );
  }
}

class ResultadoCompatibilidad {
  final String veredicto; // COMPATIBLE, SEGREGAR, NUNCA
  final String? razon;
  final List<Map<String, dynamic>>? conflictos;

  ResultadoCompatibilidad({
    required this.veredicto,
    this.razon,
    this.conflictos,
  });

  factory ResultadoCompatibilidad.fromJson(Map<String, dynamic> json) {
    return ResultadoCompatibilidad(
      veredicto: json['veredicto'] ?? 'SEGREGAR',
      razon: json['razon'],
      conflictos: json['conflictos'] != null 
          ? List<Map<String, dynamic>>.from(json['conflictos'])
          : null,
    );
  }
}
