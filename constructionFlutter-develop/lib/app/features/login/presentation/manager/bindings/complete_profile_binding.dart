import 'package:get/get.dart';

import '../../../../register/data/repositories/register_repo.dart';
import '../controllers/complete_profile_controller.dart';
import '../../../../../core/core.dart';

class CompleteProfileBinding extends Bindings {
  @override
  void dependencies() {

    // Ensure HiveHelper is available
    if (!Get.isRegistered<HiveHelper>()) {
      Get.lazyPut<HiveHelper>(() => HiveHelper());
    }
    
    // Register the CompleteProfileController
    Get.lazyPut<CompleteProfileController>(
      () => CompleteProfileController(),
    );
  }
}
