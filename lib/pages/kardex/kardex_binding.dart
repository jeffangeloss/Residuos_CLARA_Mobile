import 'package:get/get.dart';

import '../../services/sesion_service.dart';
import 'kardex_controller.dart';

class KardexBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => KardexController(sesion: SesionService.to));
  }
}
