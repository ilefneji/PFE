import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../../config/data/repositories/config_repository_impl.dart';
import '../../../config/domain/repositories/config_repository.dart';
import '../controllers/config_controller.dart';
import '../controllers/subscription_controller.dart';

class ConfigBinding extends Bindings {
  @override
  void dependencies() {
    // API Client
    Get.lazyPut<ApiClient>(() => ApiClient(), fenix: true);
    
    // Repositories
    Get.lazyPut<ConfigRepository>(
      () => ConfigRepositoryImpl(Get.find<ApiClient>()),
      fenix: true,
    );
    
    // Controllers
    Get.lazyPut<ConfigController>(
      () => ConfigController(Get.find<ConfigRepository>()),
      fenix: true,
    );
    
    Get.lazyPut<SubscriptionController>(
      () => SubscriptionController(Get.find<ConfigRepository>()),
      fenix: true,
    );
  }
}
