/// Una persona del padrón.
///
/// Sustituye al texto libre de los formularios, donde la misma persona aparece
/// como "Javier Quino" y "Javier Quino Favero". Cada entrada trae sus variantes
/// conocidas, de modo que buscar por cualquiera encuentra a la persona correcta.
class Persona {
  const Persona({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.esEncargado,
    required this.esCsbqr,
    required this.esGenerador,
    required this.enCatalogoOficial,
    required this.alias,
    this.dependencia,
    this.correo,
    this.telefono,
  });

  final int id;
  final String codigo;
  final String nombre;

  /// Nula en el personal del CSBQR, que atiende todos los laboratorios.
  final String? dependencia;

  final String? correo;
  final String? telefono;

  /// Los tres papeles del proceso real. No son excluyentes: quien encarga un
  /// laboratorio también genera residuos en él.
  final bool esEncargado;
  final bool esCsbqr;
  final bool esGenerador;

  /// Falso en quien se dio de alta sobre la marcha desde la app.
  final bool enCatalogoOficial;

  /// Escrituras del nombre encontradas en el histórico.
  final List<String> alias;

  factory Persona.fromJson(Map<String, dynamic> json) => Persona(
        id: json['id'] as int,
        codigo: json['codigo'] as String,
        nombre: json['nombre'] as String,
        dependencia: json['dependencia'] as String?,
        correo: json['correo'] as String?,
        telefono: json['telefono'] as String?,
        esEncargado: json['es_encargado'] as bool? ?? false,
        esCsbqr: json['es_csbqr'] as bool? ?? false,
        esGenerador: json['es_generador'] as bool? ?? true,
        enCatalogoOficial: json['en_catalogo_oficial'] as bool? ?? false,
        alias: (json['alias'] as List? ?? []).cast<String>(),
      );

  @override
  bool operator ==(Object other) => other is Persona && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
