import 'package:get/get.dart';

import '../../services/sesion_service.dart';
import 'inventario_controller.dart';

class InventarioBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => InventarioController(sesion: SesionService.to));
  }
}
