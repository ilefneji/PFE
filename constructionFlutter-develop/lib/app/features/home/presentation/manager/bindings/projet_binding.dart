import 'package:get/instance_manager.dart';

import '../../../../lots/presentation/manager/controllers/lot_controller.dart';
import '../controllers/user_controller.dart';

class ProjectBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => LotController(),
    );
    Get.lazyPut(
      () => UserController(),
    );
  }
}
