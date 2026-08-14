/// Un movimiento en la traza de custodia de un residuo.
class MovimientoKardex {
  const MovimientoKardex({
    required this.id,
    required this.tipoMovimiento,
    required this.motivo,
    required this.registradoPor,
    required this.registradoEn,
    this.cantidadG,
    this.laboratorioOrigen,
    this.laboratorioDestino,
    this.observacion,
  });

  final int id;

  /// ENTRADA, SALIDA, TRANSFERENCIA o AJUSTE.
  final String tipoMovimiento;
  final String motivo;

  /// Nula cuando no se movió masa: un residuo declarado por volumen no la
  /// tiene, y corregir una clasificación tampoco mueve nada.
  final double? cantidadG;

  final String? laboratorioOrigen;
  final String? laboratorioDestino;
  final String registradoPor;
  final String registradoEn;
  final String? observacion;

  factory MovimientoKardex.fromJson(Map<String, dynamic> json) => MovimientoKardex(
        id: json['id'] as int,
        tipoMovimiento: json['tipo_movimiento'] as String,
        motivo: json['motivo'] as String,
        cantidadG: (json['cantidad_g'] as num?)?.toDouble(),
        laboratorioOrigen: json['laboratorio_origen'] as String?,
        laboratorioDestino: json['laboratorio_destino'] as String?,
        registradoPor: json['registrado_por'] as String? ?? '',
        registradoEn: json['registrado_en'] as String? ?? '',
        observacion: json['observacion'] as String?,
      );
}

/// Un par de grupos en conflicto, con el motivo que da la matriz del CSBQR.
class ConflictoAcopio {
  const ConflictoAcopio({
    required this.grupoA,
    required this.grupoB,
    required this.veredicto,
    required this.razon,
  });

  final String grupoA;
  final String grupoB;
  final String veredicto;
  final String razon;

  factory ConflictoAcopio.fromJson(Map<String, dynamic> json) => ConflictoAcopio(
        grupoA: json['a'] as String? ?? '',
        grupoB: json['b'] as String? ?? '',
        veredicto: json['veredicto'] as String? ?? 'SEGREGAR',
        razon: json['razon'] as String? ?? '',
      );
}

/// Veredicto de compatibilidad para un conjunto de residuos en el acopio.
class Compatibilidad {
  const Compatibilidad({
    required this.veredicto,
    required this.conflictos,
    this.razon,
  });

  /// NUNCA, SEGREGAR o COMPATIBLE. Es el veredicto **almacenado** en la matriz
  /// del CSBQR, no uno derivado: derivarlo dejaba 24 combinaciones peligrosas
  /// respondiendo SEGREGAR cuando la matriz dice NUNCA.
  final String veredicto;
  final String? razon;
  final List<ConflictoAcopio> conflictos;

  bool get esProhibido => veredicto == 'NUNCA';

  factory Compatibilidad.fromJson(Map<String, dynamic> json) => Compatibilidad(
        veredicto: json['veredicto'] as String? ?? 'SEGREGAR',
        razon: json['razon'] as String?,
        conflictos: (json['conflictos'] as List? ?? [])
            .map((c) => ConflictoAcopio.fromJson(c as Map<String, dynamic>))
            .toList(),
      );
}
