import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../domain/repositories/project_repository.dart';
import '../controllers/project_controller.dart';

class ProjectBinding extends Bindings {
  @override
  void dependencies() {
    // Register project repository
    Get.lazyPut<ProjectRepository>(
      () => ProjectRepositoryImpl(apiClient: Get.find<ApiClient>()),
    );

    // Register project controller
    Get.lazyPut<ProjectController>(
      () => ProjectController(projectRepository: Get.find<ProjectRepository>()),
    );
  }
}
