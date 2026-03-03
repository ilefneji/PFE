import 'package:get/instance_manager.dart';

import '../../../../login/login.dart';
import '../controllers/register_controller.dart';


class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
          () => RegisterController(),
    );
    Get.lazyPut(
          () => LoginController(),
    );
  }
}
