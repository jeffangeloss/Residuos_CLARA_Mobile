import 'package:get/get.dart';

import '../../services/catalogo_service.dart';
import '../../services/personal_service.dart';
import '../../services/sesion_service.dart';
import 'visita_controller.dart';

class VisitaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => VisitaController(
        sesion: SesionService.to,
        catalogos: CatalogoService.to,
        personal: PersonalService.to,
      ),
    );
  }
}
