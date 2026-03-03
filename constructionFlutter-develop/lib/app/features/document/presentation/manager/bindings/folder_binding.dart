import 'package:get/instance_manager.dart';

import '../controllers/file_controller.dart';
import '../controllers/folder_controller.dart';

class FolderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => FolderController(),
    );
    Get.put(
     FileController(),
    );
  }
}
