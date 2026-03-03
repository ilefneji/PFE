import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:constructionflutter/app/features/login/data/data_sources/login_client.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/user.dart';

class LoginDataSourceImpl implements LoginDataSource {
  @override
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(AppServiceApi.login,
          params: {
            'email': email,
            'password': password,
          },
          options: Options(method: Method.post.name));
      return UserModel.fromJson(response['data']);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<dynamic?> forgetPassword({
    required String email,
  }) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.forgotPassword,
        params: {
          'email': email,
        },
        options: Options(method: Method.post.name),
      );
      print(response);
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<dynamic?> verificationResetPasswordCode({
    required String email,
    required int resetCode,
  }) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.validateResetCode,
        params: {'email': email, 'resetCode': resetCode},
        options: Options(method: Method.post.name),
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<dynamic?> changePassword({
    required String email,
    required String resetCode,
    required String newPassword,
  }) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.resetPassword,
        params: {'email': email, 'resetCode': resetCode, 'newPassword': newPassword},
        options: Options(method: Method.post.name),
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<UserModel?> googleLogin({required String token}) async {
    try {
      print('Sending Google token to backend: $token');
      final response = await injector<NetworkCall>().request(
        AppServiceApi.googleLogin,
        params: {'token': token},
        options: Options(method: Method.post.name),
      );
      print('Backend response for Google login: $response');
      


      return UserModel.fromJson(response);
    } catch (error) {
      print('Error during Google login: $error');
      rethrow;
    }
  }

  @override
  Future<UserModel?> googleRegister({required String token}) async {
    try {
      print('Sending Google token to backend for registration: $token');
      final response = await injector<NetworkCall>().request(
        AppServiceApi.googleRegister,
        params: {'token': token},
        options: Options(method: Method.post.name),
      );
      print('Backend response for Google registration: $response');
      
      if (response == null) {
        throw Exception('Null response from server');
      }

      if (response['data'] == null) {
        throw Exception('No data in response: $response');
      }

      return UserModel.fromJson(response);
    } catch (error) {
      print('Error during Google registration: $error');
      rethrow;
    }
  }

  @override
  Future<UserModel?> microsoftLogin({required String token}) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.microsoftLogin,
        params: {'token': token},
        options: Options(method: Method.post.name),
      );
      return UserModel.fromJson(response['data']);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<UserModel?> microsoftRegister({required String token}) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.microsoftRegister,
        params: {'token': token},
        options: Options(method: Method.post.name),
      );
      return UserModel.fromJson(response['data']);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<UserModel?> appleLogin({required String token}) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.appleLogin,
        params: {'token': token},
        options: Options(method: Method.post.name),
      );
      return UserModel.fromJson(response['data']);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<UserModel?> appleRegister({required String token}) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.appleRegister,
        params: {'token': token},
        options: Options(method: Method.post.name),
      );
      return UserModel.fromJson(response['data']);
    } catch (error) {
      rethrow;
    }
  }
  
  @override
  Future<bool> updateDeviceToken({required int userId, required String deviceToken}) async {
    try {
      final Map<String, dynamic> response = await injector<NetworkCall>().request(
        AppServiceApi.updateToken,
        params: {
          'deviceToken': deviceToken,
          'idUser': userId,
        },
        options: Options(method: Method.patch.name),
      );
      
      return response['success'] ?? false;
    } catch (error) {
      return false;
    }
  }
}
