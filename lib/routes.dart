import 'package:get/get.dart';

import 'pages/acopio/acopio_binding.dart';
import 'pages/acopio/acopio_page.dart';
import 'pages/asistente/asistente_binding.dart';
import 'pages/asistente/asistente_page.dart';
import 'pages/etiqueta/etiqueta_page.dart';
import 'pages/inventario/inventario_binding.dart';
import 'pages/inventario/inventario_page.dart';
import 'pages/kardex/kardex_binding.dart';
import 'pages/kardex/kardex_page.dart';
import 'pages/propuesta/propuesta_binding.dart';
import 'pages/propuesta/propuesta_page.dart';
import 'pages/visita/visita_binding.dart';
import 'pages/visita/visita_page.dart';

/// Nombres de las rutas, en un solo sitio para no escribirlas a mano.
abstract class Rutas {
  static const visita = '/visita';
  static const asistente = '/asistente';
  static const propuesta = '/propuesta';
  static const inventario = '/inventario';
  static const acopio = '/acopio';
  static const kardex = '/kardex';
  static const etiqueta = '/etiqueta';
}

/// Vuelve a la pantalla anterior, o a [alternativa] si no hay ninguna.
///
/// La barra inferior navega con `Get.offAllNamed`, que vacía la pila: al entrar
/// a una pantalla desde ahí no queda nada que desapilar y `Get.back()` no hace
/// nada. Sin este respaldo, el botón "Atrás" del asistente no respondía y la
/// pantalla quedaba sin salida.
void volverAtras({String alternativa = Rutas.visita}) {
  if (Get.key.currentState?.canPop() ?? false) {
    Get.back();
  } else {
    Get.offAllNamed(alternativa);
  }
}

/// Cada pantalla con su binding, como en `ULima_Frontend_IS2`: el controlador
/// se construye al entrar y se libera al salir, sin instanciarlo a mano.
abstract class Paginas {
  static final lista = <GetPage>[
    GetPage(
      name: Rutas.visita,
      page: () => const VisitaPage(),
      binding: VisitaBinding(),
    ),
    GetPage(
      name: Rutas.asistente,
      page: () => const AsistentePage(),
      binding: AsistenteBinding(),
    ),
    GetPage(
      name: Rutas.propuesta,
      page: () => const PropuestaPage(),
      binding: PropuestaBinding(),
    ),
    GetPage(
      name: Rutas.inventario,
      page: () => const InventarioPage(),
      binding: InventarioBinding(),
    ),
    GetPage(
      name: Rutas.acopio,
      page: () => const AcopioPage(),
      binding: AcopioBinding(),
    ),
    GetPage(
      name: Rutas.kardex,
      page: () => const KardexPage(),
      binding: KardexBinding(),
    ),
    GetPage(
      name: Rutas.etiqueta,
      page: () => const EtiquetaPage(),
    ),
  ];
}
