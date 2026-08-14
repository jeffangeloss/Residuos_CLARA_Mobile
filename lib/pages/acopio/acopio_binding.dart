import 'package:get/get.dart';

import '../../services/sesion_service.dart';
import 'acopio_controller.dart';

class AcopioBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AcopioController(sesion: SesionService.to));
  }
}
