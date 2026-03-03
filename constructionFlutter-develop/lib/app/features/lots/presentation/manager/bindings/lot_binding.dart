import 'package:get/instance_manager.dart';

import '../controllers/lot_controller.dart';

class LotBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      LotController(),
    );


  }
}
