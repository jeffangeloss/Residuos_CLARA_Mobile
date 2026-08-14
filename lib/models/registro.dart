import 'residuo.dart';

/// La cabecera de una visita, con los residuos declarados contra ella.
///
/// Es la estructura del proceso real: se visita un laboratorio una vez y allí
/// se declaran varios envases. El formato oficial se emite por registro.
class Registro {
  const Registro({
    required this.idRegistro,
    required this.responsableEncargado,
    required this.fecha,
    required this.totalResiduos,
    required this.residuos,
    this.dependencia,
    this.laboratorio,
    this.elaboradoPor,
    this.telefonoContacto,
    this.comentariosGenerales,
  });

  /// Formato `DDMMAAAAnnnnnn-XXXX`, con sufijo derivado del nombre.
  final String idRegistro;

  final String? dependencia;
  final String? laboratorio;

  /// "Responsable o Encargado" del formato: la persona a cargo del laboratorio.
  /// No confundir con el responsable de generación de cada residuo.
  final String responsableEncargado;

  final String? elaboradoPor;
  final String fecha;
  final String? telefonoContacto;
  final String? comentariosGenerales;
  final int totalResiduos;

  /// Solo llega en `GET /registros/{id}`; el listado devuelve la lista vacía.
  final List<Residuo> residuos;

  Registro copiarCon({int? totalResiduos, List<Residuo>? residuos}) => Registro(
        idRegistro: idRegistro,
        dependencia: dependencia,
        laboratorio: laboratorio,
        responsableEncargado: responsableEncargado,
        elaboradoPor: elaboradoPor,
        fecha: fecha,
        telefonoContacto: telefonoContacto,
        comentariosGenerales: comentariosGenerales,
        totalResiduos: totalResiduos ?? this.totalResiduos,
        residuos: residuos ?? this.residuos,
      );

  factory Registro.fromJson(Map<String, dynamic> json) => Registro(
        idRegistro: json['id_registro'] as String,
        dependencia: json['dependencia'] as String?,
        laboratorio: json['laboratorio'] as String?,
        responsableEncargado: json['responsable_encargado'] as String? ?? '',
        elaboradoPor: json['elaborado_por'] as String?,
        fecha: json['fecha'] as String? ?? '',
        telefonoContacto: json['telefono_contacto'] as String?,
        comentariosGenerales: json['comentarios_generales'] as String?,
        totalResiduos: json['total_residuos'] as int? ?? 0,
        residuos: (json['residuos'] as List? ?? [])
            .map((r) => Residuo.fromJson(r as Map<String, dynamic>))
            .toList(),
      );
}
