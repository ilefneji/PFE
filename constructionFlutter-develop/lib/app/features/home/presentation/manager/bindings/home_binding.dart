import 'package:get/instance_manager.dart';

import '../../../../notification/presentation/manager/controller/notification_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      HomeController(),
      permanent: false,
    );
    Get.put(NotificationController());
  }
}
