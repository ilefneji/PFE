import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final ApiClient _apiClient;

  UserRepositoryImpl(this._apiClient);

  @override
  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _apiClient.get('/users');
      
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> usersJson = response.data['data'];
        return usersJson.map((json) => UserModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      print('Error getting users: ${e.message}');
      return [];
    } catch (e) {
      print('Unexpected error getting users: $e');
      return [];
    }
  }

  @override
  Future<UserModel?> getUserById(int id) async {
    try {
      final response = await _apiClient.get('/users/$id');
      
      if (response.statusCode == 200 && response.data != null) {
        return UserModel.fromJson(response.data["user"]);
      }
      return null;
    } on DioException catch (e) {
      print('Error getting user: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error getting user: $e');
      return null;
    }
  }

  @override
  Future<UserModel?> createUser(UserModel user) async {
    try {
      final response = await _apiClient.post(
        '/users',
        data: user.toJson(),
      );
      
      if (response.statusCode == 201 && response.data != null) {
        return UserModel.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print('Error creating user: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error creating user: $e');
      return null;
    }
  }

  @override
  Future<bool> updateUser(UserModel user) async {
    try {
      if (user.id == null) {
        print('Cannot update user without an ID');
        return false;
      }
      
      final response = await _apiClient.put(
        '/users/${user.id}',
        data: user.toJson(),
      );
      
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Error updating user: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error updating user: $e');
      return false;
    }
  }

  @override
  Future<bool> deleteUser(int id) async {
    try {
      final response = await _apiClient.delete('/users/$id');
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Error deleting user: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error deleting user: $e');
      return false;
    }
  }

  @override
  Future<bool> activateUser(int id) async {
    try {
      final response = await _apiClient.post('/users/reactivate-admin-user/$id');
      return response.statusCode == 201;
    } on DioException catch (e) {
      print('Error activating user: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error activating user: $e');
      return false;
    }
  }

  @override
  Future<bool> deactivateUser(int id) async {
    try {
      final response = await _apiClient.post('/users/deactivate-admin-user/$id');
      return response.statusCode == 201;
    } on DioException catch (e) {
      print('Error deactivating user: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error deactivating user: $e');
      return false;
    }
  }
}
