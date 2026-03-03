import 'package:get/instance_manager.dart';

import '../../../../events/presentation/manager/controllers/pv_controller.dart';
import '../../../../events/presentation/manager/controllers/rapport_event_controller.dart';
import '../controllers/event_report_controller.dart';


class EventRapportBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      EventRapportController(),
    );
    Get.put(
      RapportEventController(),
    );

  }
}
