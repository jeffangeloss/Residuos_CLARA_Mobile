import 'package:get/get.dart';

import '../../services/catalogo_service.dart';
import '../../services/sesion_service.dart';
import 'propuesta_controller.dart';

class PropuestaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => PropuestaController(
        sesion: SesionService.to,
        catalogos: CatalogoService.to,
      ),
    );
  }
}
