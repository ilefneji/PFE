import 'package:get/get.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../data/repositories/organization_repository_impl.dart';
import '../controllers/organization_controller.dart';

class OrganizationBinding extends Bindings {
  @override
  void dependencies() {
    // Register API client if not already registered
    if (!Get.isRegistered<ApiClient>()) {
      Get.put(ApiClient());
    }

    // Register repository
    final repository = OrganizationRepositoryImpl(Get.find<ApiClient>());
    
    // Register controller
    Get.put(OrganizationController(repository));
  }
}
