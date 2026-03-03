import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/repositories/project_repository.dart';
import '../models/project_model.dart';
import '../models/subscription_code_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ApiClient _apiClient;

  ProjectRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<List<ProjectModel>> getAllProjects() async {
    try {
      final response = await _apiClient.get('/projects');
      
      if (response.statusCode == 200) {
        final List<dynamic> projectsJson = response.data['data'] ?? [];
        return projectsJson.map((json) => ProjectModel.fromMap(json)).toList();
      } else {
        throw Exception('Failed to load projects: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  @override
  Future<SubscriptionCodeModel> generateSubscriptionCode({
    required int projectId,
    required int numberOfMembers,
  }) async {
    try {
      final data = {
        'projectId': projectId,
        'numberOfMembers': numberOfMembers,
      };
      
      final response = await _apiClient.post('/subscription-codes', data: data);
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        return SubscriptionCodeModel.fromMap(response.data['data']);
      } else {
        throw Exception('Failed to generate subscription code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
