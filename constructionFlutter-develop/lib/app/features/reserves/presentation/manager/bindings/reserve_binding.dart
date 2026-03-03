import 'package:get/instance_manager.dart';

import '../../../../document/presentation/manager/controllers/folder_controller.dart';
import '../../../../home/presentation/manager/controllers/user_controller.dart';
import '../../../../zone/presentation/manager/bindings/zone_binding.dart';
import '../../../../zone/presentation/manager/controllers/zone_controller.dart';
import '../controllers/reserve_controller.dart';

class ReserveBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      ReserveController(),
    );
    Get.put(
      UserController(),
    );
    Get.lazyPut(
          () => ZoneController(),
    );
  }
}
