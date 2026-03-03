import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../../users/data/repositories/user_repository_impl.dart';
import '../../../users/domain/repositories/user_repository.dart';
import '../controllers/user_controller.dart';

class UserBinding extends Bindings {
  @override
  void dependencies() {
    // Get the API client instance
    final apiClient = Get.find<ApiClient>();
    
    // Register the repository
    Get.lazyPut<UserRepository>(
      () => UserRepositoryImpl(apiClient),
    );
    
    // Register the controller
    Get.lazyPut<UserController>(
      () => UserController(Get.find<UserRepository>()),
    );
  }
}
