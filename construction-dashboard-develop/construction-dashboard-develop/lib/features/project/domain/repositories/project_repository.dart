import 'package:dio/dio.dart';

import '../../data/models/project_model.dart';
import '../../data/models/subscription_code_model.dart';

abstract class ProjectRepository {
  /// Get all projects
  /// 
  /// Returns a list of all projects
  Future<List<ProjectModel>> getAllProjects();
  
  /// Generate a subscription code for a project
  /// 
  /// [projectId] - The ID of the project
  /// [numberOfMembers] - The number of members to generate the code for
  /// 
  /// Returns the generated subscription code
  Future<SubscriptionCodeModel> generateSubscriptionCode({
    required int projectId,
    required int numberOfMembers,
  });
}
