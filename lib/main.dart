import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'configs/tema.dart';
import 'routes.dart';
import 'services/catalogo_service.dart';
import 'services/personal_service.dart';
import 'services/sesion_service.dart';

/// CLARA+ móvil, el único lugar donde se declaran residuos.
///
/// La web quedó como panel del CSBQR: consulta, exporta e imprime. Mantener dos
/// caminos de alta fue el origen de que web y móvil declararan pesos distintos
/// para la misma medición.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Los meses y los días en castellano, para las fechas de la visita.
  await initializeDateFormatting('es');

  // Servicios permanentes: viven mientras viva la app.
  //
  // La sesión tiene que sobrevivir a la navegación entre el asistente, la
  // propuesta y el acopio; los catálogos y el padrón se piden una vez y se
  // conservan, porque son datos maestros que no cambian a mitad de una visita.
  Get.put<CatalogoService>(CatalogoService(), permanent: true);
  Get.put<PersonalService>(PersonalService(), permanent: true);
  Get.put<SesionService>(SesionService(), permanent: true);

  runApp(const AppClara());
}

class AppClara extends StatelessWidget {
  const AppClara({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CLARA+ Residuos Peligrosos ULima',
      debugShowCheckedModeBanner: false,
      theme: AppTema.oscuro,
      themeMode: ThemeMode.dark,
      initialRoute: Rutas.visita,
      getPages: Paginas.lista,
      defaultTransition: Transition.cupertino,
    );
  }
}
