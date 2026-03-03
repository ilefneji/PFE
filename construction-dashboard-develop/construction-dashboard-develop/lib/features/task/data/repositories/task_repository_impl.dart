import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_control.dart';
import '../../domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final ApiClient _apiClient;

  TaskRepositoryImpl(this._apiClient);

  // Task methods
  @override
  Future<List<Task>> getTasks() async {
    try {
      final response = await _apiClient.get('/tasks');
      
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> tasksJson = response.data['data'];
        return tasksJson.map((json) => Task.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      print('Error getting tasks: ${e.message}');
      return [];
    } catch (e) {
      print('Unexpected error getting tasks: $e');
      return [];
    }
  }

  @override
  Future<Task?> getTask(int id) async {
    try {
      final response = await _apiClient.get('/tasks/$id');
      
      if (response.statusCode == 200 && response.data != null) {
        return Task.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print('Error getting task: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error getting task: $e');
      return null;
    }
  }

  @override
  Future<Task?> createTask(Task task) async {
    try {
      final response = await _apiClient.post(
        '/tasks',
        data: task.toJson(),
      );
      
      if (response.statusCode == 201 && response.data != null) {
        return Task.fromJson(response.data['data']);
      }
      return null;
    } on DioException catch (e) {
      print('Error creating task: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error creating task: $e');
      return null;
    }
  }

  @override
  Future<bool> updateTask(Task task) async {
    try {
      final response = await _apiClient.patch(
        '/tasks/${task.id}',
        data: task.toJson(),
      );
      
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Error updating task: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error updating task: $e');
      return false;
    }
  }

  @override
  Future<bool> deleteTask(int id) async {
    try {
      final response = await _apiClient.delete('/tasks/$id');
      
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Error deleting task: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error deleting task: $e');
      return false;
    }
  }
  
  // Task Control methods
  @override
  Future<List<TaskControl>> getTaskControls() async {
    try {
      final response = await _apiClient.get('/task-controls');
      
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> taskControlsJson = response.data['data'];
        return taskControlsJson.map((json) => TaskControl.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      print('Error getting task controls: ${e.message}');
      return [];
    } catch (e) {
      print('Unexpected error getting task controls: $e');
      return [];
    }
  }

  @override
  Future<TaskControl?> getTaskControl(int id) async {
    try {
      final response = await _apiClient.get('/task-controls/$id');
      
      if (response.statusCode == 200 && response.data != null) {
        return TaskControl.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print('Error getting task control: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error getting task control: $e');
      return null;
    }
  }

  @override
  Future<TaskControl?> createTaskControl(TaskControl taskControl) async {
    try {
      final response = await _apiClient.post(
        '/task-controls',
        data: taskControl.toJson(),
      );
      
      if (response.statusCode == 201 && response.data != null) {
        return TaskControl.fromJson(response.data['data']);
      }
      return null;
    } on DioException catch (e) {
      print('Error creating task control: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error creating task control: $e');
      return null;
    }
  }

  @override
  Future<bool> updateTaskControl(TaskControl taskControl) async {
    try {
      final response = await _apiClient.patch(
        '/task-controls/${taskControl.id}',
        data: taskControl.toJson(),
      );
      
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Error updating task control: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error updating task control: $e');
      return false;
    }
  }

  @override
  Future<bool> deleteTaskControl(int id) async {
    try {
      final response = await _apiClient.delete('/task-controls/$id');
      
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Error deleting task control: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error deleting task control: $e');
      return false;
    }
  }
}
