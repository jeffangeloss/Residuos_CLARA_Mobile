import 'package:get/get.dart';

import '../../services/catalogo_service.dart';
import '../../services/personal_service.dart';
import '../../services/sesion_service.dart';
import 'asistente_controller.dart';

class AsistenteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => AsistenteController(
        sesion: SesionService.to,
        catalogos: CatalogoService.to,
        personal: PersonalService.to,
      ),
    );
  }
}
