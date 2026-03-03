import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/project_model.dart';
import '../../data/models/subscription_code_model.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../domain/repositories/project_repository.dart';

class ProjectController extends GetxController {
  final ProjectRepository _projectRepository;
  
  // Observable variables
  final RxList<ProjectModel> projects = <ProjectModel>[].obs;
  final RxList<ProjectModel> filteredProjects = <ProjectModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxBool hasError = false.obs;
  final TextEditingController searchController = TextEditingController();
  
  // For subscription code generation
  final RxBool isGeneratingCode = false.obs;
  final Rx<SubscriptionCodeModel?> generatedCode = Rx<SubscriptionCodeModel?>(null);

  ProjectController({ProjectRepository? projectRepository}) 
      : _projectRepository = projectRepository ?? 
            ProjectRepositoryImpl(apiClient: Get.find<ApiClient>());

  @override
  void onInit() {
    super.onInit();
    getAllProjects();
  }

  /// Get all projects
  Future<void> getAllProjects() async {
    isLoading.value = true;
    hasError.value = false;
    error.value = '';
    
    try {
      final result = await _projectRepository.getAllProjects();
      projects.value = result;
      filteredProjects.value = result;
    } catch (e) {
      hasError.value = true;
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Search projects
  void searchProjects(String query) {
    if (query.isEmpty) {
      filteredProjects.value = projects;
      return;
    }
    
    final lowercaseQuery = query.toLowerCase();
    filteredProjects.value = projects.where((project) {
      return project.name.toLowerCase().contains(lowercaseQuery) ||
             project.description.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  /// Generate a subscription code for a project
  Future<SubscriptionCodeModel?> generateSubscriptionCode({
    required int projectId,
    required int numberOfMembers,
  }) async {
    isGeneratingCode.value = true;
    hasError.value = false;
    error.value = '';
    
    try {
      final result = await _projectRepository.generateSubscriptionCode(
        projectId: projectId,
        numberOfMembers: numberOfMembers,
      );
      generatedCode.value = result;
      return result;
    } catch (e) {
      hasError.value = true;
      error.value = e.toString();
      return null;
    } finally {
      isGeneratingCode.value = false;
    }
  }
  
  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
