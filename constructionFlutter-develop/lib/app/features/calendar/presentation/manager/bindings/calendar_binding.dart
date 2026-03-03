import 'package:get/instance_manager.dart';

import '../controllers/calendar_controller.dart';

class CalendarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => CalendarController(),
    );
  }
}
