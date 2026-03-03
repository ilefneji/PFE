import 'package:get/instance_manager.dart';

import '../../../../document/presentation/manager/controllers/folder_controller.dart';
import '../../../../home/presentation/manager/controllers/user_controller.dart';
import '../../../../zone/presentation/manager/bindings/zone_binding.dart';
import '../../../../zone/presentation/manager/controllers/zone_controller.dart';
import '../controllers/centrePartage_controller.dart';

class CentrePartageBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      CentrePartageController(),
    );

  }
}
