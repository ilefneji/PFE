import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FlutterSecureStorage _storage;
  final ApiClient _apiClient;

  AuthRepositoryImpl({
    required FlutterSecureStorage storage,
  })  : _storage = storage,
        _apiClient = ApiClient();

  @override
  Future<(User?, String?)> login(String email, String password) async {
    try {
      final response = await _apiClient.post(
        '/users/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      print('Login Response Status: ${response.statusCode}');
      print('Login Response Data: ${response.data}');

      // Check for 201 Created status code
      if (response.statusCode == 201 && response.data != null) {
        final data = response.data['data'];
        if (data != null) {
          final user = User.fromJson(data['user']);
          final token = data['token'] as String;


          if (user.isAdmin) {
            // seulement si admin, on stocke
            await _storage.write(key: 'auth_token', value: token);
            await _storage.write(key: 'user_data', value: jsonEncode(data['user']));
            return (user, token);
          } else {
            print('Login failed: user is not admin');
            return (user, token);
          }
        }
      }
      return (null, null);
    } catch (e) {
      print('Login error: $e');
      return (null, null);
    }
  }

  @override
  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'user_data');
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'auth_token');
    return token != null;
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final userData = await _storage.read(key: 'user_data');
      if (userData != null) {
        return User.fromJson(jsonDecode(userData));
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }
}
