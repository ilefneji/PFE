import 'package:get/instance_manager.dart';

import '../../../../notification/presentation/manager/controller/notification_controller.dart';
import '../../../../register/presentation/manager/controllers/register_controller.dart';
import '../controllers/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => LoginController(),
    );
    Get.lazyPut(
      () => NotificationController(),
    );

  }
}
