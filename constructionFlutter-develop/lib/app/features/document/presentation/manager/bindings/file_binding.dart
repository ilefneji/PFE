import 'package:get/instance_manager.dart';

import '../controllers/file_controller.dart';

class FileBinding extends Bindings {
  @override
  void dependencies() {

    Get.lazyPut(()=>
      FileController(),
    );

  }
}
