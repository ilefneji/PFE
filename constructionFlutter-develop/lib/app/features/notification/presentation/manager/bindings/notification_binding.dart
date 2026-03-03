import 'package:get/instance_manager.dart';

import '../controller/notification_controller.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(()=>
      NotificationController(),
    );
  }
}
