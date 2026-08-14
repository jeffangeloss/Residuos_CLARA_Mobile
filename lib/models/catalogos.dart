/// Catálogos institucionales que sirve `GET /api/v1/catalogos`.
///
/// La app no escribe ningún nombre a mano: dependencia, laboratorio, envase,
/// origen y categoría salen de aquí. Los formularios de Google admitían texto
/// libre y el resultado fueron 50 escrituras de "envase de plástico".
library;

class Laboratorio {
  const Laboratorio({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.enCatalogoOficial,
  });

  final int id;
  final String codigo;
  final String nombre;

  /// Falso en los laboratorios que el formato 2026 no lista pero que sí
  /// aparecen en el histórico. Se ofrecen igual: bloquearlos impediría
  /// declaraciones legítimas.
  final bool enCatalogoOficial;

  factory Laboratorio.fromJson(Map<String, dynamic> json) => Laboratorio(
        id: json['id'] as int,
        codigo: json['codigo'] as String,
        nombre: json['nombre'] as String,
        enCatalogoOficial: json['en_catalogo_oficial'] as bool? ?? false,
      );
}

class Dependencia {
  const Dependencia({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.laboratorios,
    this.tokenFormato,
  });

  final int id;
  final String codigo;
  final String nombre;
  final String? tokenFormato;
  final List<Laboratorio> laboratorios;

  factory Dependencia.fromJson(Map<String, dynamic> json) => Dependencia(
        id: json['id'] as int,
        codigo: json['codigo'] as String,
        nombre: json['nombre'] as String,
        tokenFormato: json['token_formato'] as String?,
        laboratorios: (json['laboratorios'] as List? ?? [])
            .map((l) => Laboratorio.fromJson(l as Map<String, dynamic>))
            .toList(),
      );
}

class TipoEnvase {
  const TipoEnvase({required this.id, required this.codigo, required this.nombre});

  final int id;
  final String codigo;
  final String nombre;

  factory TipoEnvase.fromJson(Map<String, dynamic> json) => TipoEnvase(
        id: json['id'] as int,
        codigo: json['codigo'] as String,
        nombre: json['nombre'] as String,
      );
}

/// Una de las 15 categorías de la ontología ULima.
class CategoriaUlima {
  const CategoriaUlima({
    required this.id,
    required this.nombre,
    required this.caracteristicaPrincipal,
    required this.caracteristicaDeclaracion,
    required this.claseSunat,
    required this.claseBasilea,
    required this.grupoCompatibilidad,
    required this.envaseRecomendado,
    required this.noMezclarCon,
  });

  final String id;
  final String nombre;

  /// Vocabulario descriptivo del Gem: "Corrosivo".
  final String caracteristicaPrincipal;

  /// Valor exacto del desplegable del formato 2026: "Corrosividad". El Excel
  /// valida contra esa lista, así que el descriptivo no sirve para exportar.
  final String caracteristicaDeclaracion;

  final String claseSunat;
  final String claseBasilea;
  final String grupoCompatibilidad;
  final String envaseRecomendado;

  /// Texto literal del Gem. Es el que se imprime en la etiqueta.
  final String noMezclarCon;

  /// El texto troceado para mostrarlo como píldoras en la interfaz.
  List<String> get incompatibilidades => noMezclarCon
      .split(RegExp(r'[,;·]'))
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  factory CategoriaUlima.fromJson(Map<String, dynamic> json) => CategoriaUlima(
        id: json['id'] as String,
        nombre: json['nombre'] as String,
        caracteristicaPrincipal: json['caracteristica_principal'] as String? ?? '',
        caracteristicaDeclaracion: json['caracteristica_declaracion'] as String? ?? '',
        claseSunat: json['clase_sunat'] as String? ?? '',
        claseBasilea: json['clase_basilea'] as String? ?? '',
        grupoCompatibilidad: json['grupo_compatibilidad'] as String? ?? 'AISLAR',
        envaseRecomendado: json['envase_recomendado'] as String? ?? '',
        noMezclarCon: json['no_mezclar_con'] as String? ?? '',
      );
}

class Catalogos {
  const Catalogos({
    required this.dependencias,
    required this.tiposEnvase,
    required this.categorias,
    required this.origenes,
    required this.estadosFisicos,
    required this.unidades,
    required this.exigirPesajeEnKg,
  });

  final List<Dependencia> dependencias;
  final List<TipoEnvase> tiposEnvase;
  final List<CategoriaUlima> categorias;
  final List<String> origenes;
  final List<String> estadosFisicos;
  final List<String> unidades;

  /// Política de captura, decidida en el backend. La app la consulta en vez de
  /// repetirla: con la regla escrita en los dos lados, cambiarla en uno solo
  /// dejaría al móvil aceptando lo que el servidor rechaza.
  final bool exigirPesajeEnKg;

  factory Catalogos.fromJson(Map<String, dynamic> json) => Catalogos(
        dependencias: (json['dependencias'] as List? ?? [])
            .map((d) => Dependencia.fromJson(d as Map<String, dynamic>))
            .toList(),
        tiposEnvase: (json['tipos_envase'] as List? ?? [])
            .map((e) => TipoEnvase.fromJson(e as Map<String, dynamic>))
            .toList(),
        categorias: (json['categorias'] as List? ?? [])
            .map((c) => CategoriaUlima.fromJson(c as Map<String, dynamic>))
            .toList(),
        origenes: (json['origenes'] as List? ?? []).cast<String>(),
        estadosFisicos: (json['estados_fisicos'] as List? ?? []).cast<String>(),
        unidades: (json['unidades'] as List? ?? []).cast<String>(),
        exigirPesajeEnKg: json['exigir_pesaje_en_kg'] as bool? ?? true,
      );

  Dependencia? dependenciaPorNombre(String? nombre) {
    if (nombre == null) return null;
    for (final dependencia in dependencias) {
      if (dependencia.nombre == nombre) return dependencia;
    }
    return null;
  }

  CategoriaUlima? categoriaPorId(String? id) {
    if (id == null) return null;
    for (final categoria in categorias) {
      if (categoria.id == id) return categoria;
    }
    return null;
  }
}
