/// Pruebas de la captura móvil.
///
/// Verifican lo que la app decide por su cuenta antes de llamar al servidor:
/// el pesaje, las validaciones de cada paso, la exclusión de los indicadores y
/// el estado de la visita. Las reglas de dominio están probadas en el backend;
/// lo que se comprueba aquí es que el móvil no deje pasar lo que el servidor
/// va a rechazar, ni presente como resultado algo que no vino de él.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:residuos_clara_mobile/models/catalogos.dart';
import 'package:residuos_clara_mobile/models/persona.dart';
import 'package:residuos_clara_mobile/models/registro.dart';
import 'package:residuos_clara_mobile/models/residuo.dart';
import 'package:residuos_clara_mobile/pages/asistente/asistente_controller.dart';
import 'package:residuos_clara_mobile/services/api_client.dart';
import 'package:residuos_clara_mobile/services/catalogo_service.dart';
import 'package:residuos_clara_mobile/services/personal_service.dart';
import 'package:residuos_clara_mobile/services/registro_service.dart';
import 'package:residuos_clara_mobile/services/sesion_service.dart';

const _catalogosDePrueba = {
  'dependencias': [
    {
      'id': 1,
      'codigo': 'DEP-IND',
      'nombre': 'Ingeniería Industrial',
      'token_formato': 'Ingeniería_Industrial',
      'en_catalogo_oficial': true,
      'laboratorios': [
        {'id': 1, 'codigo': 'LAB-IND-01', 'nombre': 'Química General',
         'en_catalogo_oficial': true},
        {'id': 2, 'codigo': 'LAB-IND-02', 'nombre': 'Tópico',
         'en_catalogo_oficial': false},
      ],
    },
  ],
  'tipos_envase': [
    {'id': 1, 'codigo': 'ENV-BID', 'nombre': 'Bidón de plástico'},
  ],
  'categorias': [
    {
      'id': 'acidos-corrosivos',
      'nombre': 'Ácidos corrosivos',
      'grupo_compatibilidad': 'ÁCIDO',
      'clase_basilea': 'H8',
      'no_mezclar_con': 'bases, metales, oxidantes; cianuros',
    },
  ],
  'origenes': ['Académico', 'Proyecto', 'Otros'],
  'estados_fisicos': ['Líquido', 'Sólido'],
  'unidades': ['Kg', 'L'],
  'exigir_pesaje_en_kg': true,
};

final _visitaDePrueba = Registro.fromJson({
  'id_registro': '13082026000000-QUIN',
  'dependencia': 'Ingeniería Industrial',
  'laboratorio': 'Química General',
  'responsable_encargado': 'Javier Quino Favero',
  'elaborado_por': 'Christian Querevalú Borja',
  'fecha': '2026-08-13',
  'total_residuos': 0,
});

Persona _persona(String nombre) => Persona.fromJson({
      'id': nombre.hashCode,
      'codigo': 'PER-TEST',
      'nombre': nombre,
      'es_generador': true,
    });

void main() {
  group('Catálogos', () {
    late CatalogoService catalogos;

    setUp(() {
      catalogos = CatalogoService();
      catalogos.catalogos.value = Catalogos.fromJson(_catalogosDePrueba);
    });

    test('los laboratorios se acotan a su dependencia', () {
      expect(catalogos.laboratoriosDe('Ingeniería Industrial'), hasLength(2));
      // Un laboratorio homónimo de otra facultad no debe aparecer aquí.
      expect(catalogos.laboratoriosDe('Ingeniería Civil'), isEmpty);
    });

    test('marca qué laboratorios están fuera del catálogo oficial', () {
      final laboratorios = catalogos.laboratoriosDe('Ingeniería Industrial');
      expect(laboratorios.firstWhere((l) => l.nombre == 'Tópico').enCatalogoOficial, isFalse);
      expect(
        laboratorios.firstWhere((l) => l.nombre == 'Química General').enCatalogoOficial,
        isTrue,
      );
    });

    test('trocea el texto literal del Gem para mostrarlo como píldoras', () {
      final categoria = catalogos.categorias.first;
      expect(categoria.incompatibilidades,
          ['bases', 'metales', 'oxidantes', 'cianuros']);
    });

    test('sin catálogos cargados, exige el pesaje', () {
      // Es la política más estricta: pedir un peso de más es preferible a
      // aceptar una declaración que el servidor va a rechazar.
      expect(CatalogoService().exigirPesajeEnKg, isTrue);
    });
  });

  group('Padrón de personal', () {
    late PersonalService personal;

    setUp(() {
      personal = PersonalService();
      personal.padron.assignAll([
        Persona.fromJson({
          'id': 1, 'codigo': 'PER-0001', 'nombre': 'Javier Quino Favero',
          'dependencia': 'Ingeniería Industrial',
          'es_encargado': true, 'es_generador': true,
          'alias': ['Javier Quino'],
        }),
        Persona.fromJson({
          'id': 2, 'codigo': 'PER-0002', 'nombre': 'Henrry Delgado Ortega',
          'dependencia': 'Ingeniería Civil', 'es_encargado': true,
        }),
        Persona.fromJson({
          'id': 3, 'codigo': 'PER-0003', 'nombre': 'Christian Querevalú Borja',
          'es_csbqr': true, 'es_generador': true,
        }),
      ]);
    });

    test('los encargados se acotan a la dependencia de la visita', () {
      final nombres = personal
          .encargados(dependencia: 'Ingeniería Industrial')
          .map((p) => p.nombre);
      expect(nombres, contains('Javier Quino Favero'));
      expect(nombres, isNot(contains('Henrry Delgado Ortega')));
    });

    test('el personal del CSBQR aparece en cualquier dependencia', () {
      // No tiene dependencia propia porque atiende todos los laboratorios;
      // filtrarlo fuera dejaría al móvil sin a quién atribuir la elaboración.
      final nombres = personal
          .generadores(dependencia: 'Ingeniería Civil')
          .map((p) => p.nombre);
      expect(nombres, contains('Christian Querevalú Borja'));
    });

    test('conserva las variantes con que se escribió cada nombre', () {
      final javier = personal.padron.firstWhere((p) => p.id == 1);
      expect(javier.alias, contains('Javier Quino'));
    });
  });

  group('Asistente de captura', () {
    late AsistenteController asistente;

    setUp(() {
      Get.testMode = true;

      final catalogos = CatalogoService()
        ..catalogos.value = Catalogos.fromJson(_catalogosDePrueba);
      final personal = PersonalService()
        ..padron.assignAll([_persona('Silvia Ponce')]);
      final sesion = SesionService(servicio: RegistroService())
        ..visita.value = _visitaDePrueba;

      asistente = AsistenteController(
        sesion: sesion,
        catalogos: catalogos,
        personal: personal,
      );
    });

    tearDown(Get.reset);

    test('el peso neto sale de restar la tara y pasar a kilogramos', () {
      asistente.pesoBruto.text = '3100';
      asistente.tara.text = '600';
      asistente.recalcularNeto();

      expect(asistente.netoKg.value, closeTo(2.5, 0.0001));
    });

    test('acepta la coma decimal del teclado del teléfono', () {
      asistente.pesoBruto.text = '3100,5';
      asistente.tara.text = '600';
      asistente.recalcularNeto();

      expect(asistente.netoKg.value, closeTo(2.5005, 0.0001));
    });

    test('el neto nunca es negativo', () {
      asistente.pesoBruto.text = '100';
      asistente.tara.text = '500';
      asistente.recalcularNeto();

      expect(asistente.netoKg.value, 0);
    });

    test('avisa cuando la tara supera al peso bruto', () {
      // Es lo que ocurre al intercambiar los dos campos.
      asistente.pesoBruto.text = '600';
      asistente.tara.text = '3100';

      expect(asistente.taraSuperaAlBruto, isTrue);
    });

    test('el paso 1 exige actividad, descripción y responsable', () {
      expect(asistente.loQueFalta, contains('actividad'));

      asistente.actividad.text = 'Titulación ácido-base';
      expect(asistente.loQueFalta, contains('Describa'));

      asistente.descripcion.text = 'Solución residual de ácido sulfúrico';
      expect(asistente.loQueFalta, contains('generó'));

      asistente.responsable.value = _persona('Silvia Ponce');
      expect(asistente.loQueFalta, isNull);
    });

    test('el paso 2 no deja pasar sin pesaje', () {
      _completarPaso1(asistente);
      asistente.avanzar();

      expect(asistente.paso.value, 2);
      expect(asistente.loQueFalta, contains('balanza'));

      asistente.pesoBruto.text = '3100';
      expect(asistente.loQueFalta, isNull);
    });

    test('no avanza de paso mientras falte algo, y lo dice', () {
      asistente.avanzar();

      expect(asistente.paso.value, 1);
      expect(asistente.error.value, isNotNull);
    });

    test('los indicadores explícitos son excluyentes', () {
      // Cada uno fija una categoría distinta; dos a la vez no significan nada.
      asistente.alternarIndicador(Indicador.punzocortante);
      expect(asistente.indicador.value, Indicador.punzocortante);

      asistente.alternarIndicador(Indicador.biologico);
      expect(asistente.indicador.value, Indicador.biologico);
    });

    test('un indicador se puede desmarcar', () {
      asistente.alternarIndicador(Indicador.aerosol);
      asistente.alternarIndicador(Indicador.aerosol);

      expect(asistente.indicador.value, isNull);
    });

    test('no admite el mismo insumo dos veces', () {
      // La tabla tiene unicidad por declaración e insumo: un duplicado sería
      // un error de integridad, no una entrada válida.
      asistente.nuevoInsumo.text = 'ácido sulfúrico 98%';
      asistente.agregarInsumo();
      asistente.nuevoInsumo.text = 'Ácido Sulfúrico 98%';
      asistente.agregarInsumo();

      expect(asistente.insumos, hasLength(1));
    });

    test('descarta un insumo vacío', () {
      asistente.nuevoInsumo.text = '   ';
      asistente.agregarInsumo();

      expect(asistente.insumos, isEmpty);
    });
  });

  group('Sesión de visita', () {
    late SesionService sesion;

    setUp(() {
      sesion = SesionService(servicio: RegistroService())
        ..visita.value = _visitaDePrueba;
    });

    test('distingue los residuos revisados de los que no', () {
      sesion.residuos.assignAll([
        _residuo('A', confirmada: false),
        _residuo('B', confirmada: true),
        _residuo('C', confirmada: false),
      ]);

      expect(sesion.pendientesDeRevision.map((r) => r.idResiduo), ['A', 'C']);
    });

    test('quien revisa es quien elabora la declaración', () {
      expect(sesion.revisor, 'Christian Querevalú Borja');
    });

    test('sin elaborador, revisa el encargado del laboratorio', () {
      sesion.visita.value = Registro.fromJson({
        'id_registro': '13082026000001-QUIN',
        'responsable_encargado': 'Javier Quino Favero',
        'fecha': '2026-08-13',
      });

      expect(sesion.revisor, 'Javier Quino Favero');
    });

    test('actualizar un residuo revisado lo sustituye en la lista', () {
      sesion.residuos.assignAll([_residuo('A', confirmada: false)]);
      sesion.seleccionar(sesion.residuos.first);

      sesion.actualizar(_residuo('A', confirmada: true));

      expect(sesion.residuos.single.clasificacionConfirmada, isTrue);
      expect(sesion.seleccionado.value!.clasificacionConfirmada, isTrue);
    });

    test('cerrar la visita deja la sesión limpia', () {
      sesion.residuos.assignAll([_residuo('A')]);
      sesion.seleccionar(sesion.residuos.first);

      sesion.cerrar();

      expect(sesion.hayVisitaAbierta, isFalse);
      expect(sesion.residuos, isEmpty);
      expect(sesion.seleccionado.value, isNull);
    });
  });

  group('Lectura de la respuesta del servidor', () {
    test('un residuo trae las observaciones de manejo', () {
      final residuo = Residuo.fromJson({
        'id_residuo': '13082026000001-PONC',
        'observaciones': ['Llenar como máximo al 75%', 'Verifique antes de rotular'],
      });

      expect(residuo.observaciones, hasLength(2));
    });

    test('detecta que la propuesta fue corregida por una persona', () {
      final residuo = Residuo.fromJson({
        'id_residuo': 'X',
        'categoria_id': 'metales-pesados',
        'categoria_propuesta_id': 'acidos-corrosivos',
        'clasificacion_confirmada': true,
        'clasificacion_corregida': true,
      });

      expect(residuo.pendienteDeRevision, isFalse);
      expect(residuo.clasificacionCorregida, isTrue);
    });

    test('las dimensiones incompletas no se inventan', () {
      final residuo = Residuo.fromJson({'id_residuo': 'X', 'ancho_cm': 18.0});

      expect(residuo.dimensiones, '—');
    });

    test('las dimensiones completas se leen en centímetros', () {
      final residuo = Residuo.fromJson({
        'id_residuo': 'X',
        'ancho_cm': 18.0, 'alto_cm': 28.5, 'profundidad_cm': 18.0,
      });

      expect(residuo.dimensiones, '18 × 28.5 × 18 cm');
    });
  });

  group('Cliente de la API', () {
    test('un error de validación se lee del detalle de FastAPI', () {
      // El servidor puede responder con `detail` o con `message`; la app tiene
      // que enseñar un texto útil en ambos casos y no la estructura interna.
      final excepcion = ApiException(422, 'Toda declaración debe pesarse en balanza');

      expect(excepcion.toString(), contains('balanza'));
      expect(excepcion.esConflicto, isFalse);
    });

    test('reconoce el conflicto de ciclo de vida', () {
      expect(ApiException(409, 'No se permite pasar de DISPUESTO').esConflicto, isTrue);
    });
  });
}

void _completarPaso1(AsistenteController asistente) {
  asistente.actividad.text = 'Titulación ácido-base';
  asistente.descripcion.text = 'Solución residual de ácido sulfúrico';
  asistente.responsable.value = _persona('Silvia Ponce');
}

Residuo _residuo(String id, {bool confirmada = false}) => Residuo.fromJson({
      'id_residuo': id,
      'clasificacion_confirmada': confirmada,
    });
