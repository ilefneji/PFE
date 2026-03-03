import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../../task/data/repositories/task_repository_impl.dart';
import '../../../task/domain/repositories/task_repository.dart';
import '../controllers/task_control_controller.dart';
import '../controllers/task_controller.dart';

class TaskBinding extends Bindings {
  @override
  void dependencies() {
    // API Client
    final apiClient = Get.find<ApiClient>();
    
    // Repositories
    Get.lazyPut<TaskRepository>(
      () => TaskRepositoryImpl(apiClient),
      fenix: true,
    );
    
    // Controllers
    Get.lazyPut<TaskController>(
      () => TaskController(Get.find<TaskRepository>()),
      fenix: true,
    );
    
    Get.lazyPut<TaskControlController>(
      () => TaskControlController(Get.find<TaskRepository>()),
      fenix: true,
    );
  }
}
