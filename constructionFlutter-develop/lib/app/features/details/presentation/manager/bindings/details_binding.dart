import 'package:get/instance_manager.dart';

import '../controllers/details_controller.dart';

class DetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => DetailsController(),
    );
  }
}
