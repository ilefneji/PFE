import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../../task/domain/repositories/task_repository.dart';
import '../../data/repositories/lot_repository_impl.dart';
import '../../domain/repositories/lot_repository.dart';
import '../controllers/lot_controller.dart';

class LotBinding extends Bindings {
  @override
  void dependencies() {
    // Repository
    Get.lazyPut<LotRepository>(
      () => LotRepositoryImpl(Get.find<ApiClient>()),
    );
    
    // Controller
    Get.lazyPut<LotController>(
      () => LotController(
        Get.find<LotRepository>(),
        Get.find<TaskRepository>(),
      ),
    );
  }
}
