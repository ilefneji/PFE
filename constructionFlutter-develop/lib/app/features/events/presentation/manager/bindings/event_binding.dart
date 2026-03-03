import 'package:get/instance_manager.dart';

import '../../../../home/presentation/manager/controllers/user_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/pv_controller.dart';
import '../controllers/rapport_event_controller.dart';

class EventBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      EventController(),
    );
    Get.put(
      UserController(),
    );
    Get.put(
      RapportEventController(),
    );
    Get.put(
      PVController(),
    );
  }
}
