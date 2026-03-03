import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:constructionflutter/app/features/register/data/data_sources/register_client.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../../../login/data/models/user.dart';

class RegisterDataSourceImpl implements RegisterDataSource {
  @override
  Future<User?> inviteUser({
    required String email,
  }) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.invite,
        params: {
          'email': email,
        },
        options: Options(method: Method.post.name),
      );
      return User.fromJson(response['data']['newUser']);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<User?> resendActivationCode({
    required String email,
  }) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.resendCode,
        params: {
          'email': email,
        },
        options: Options(method: Method.post.name),
      );
      return User.fromJson(response['data']['newUser']);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<UserModel?> register(
      {required String email,
      required String? password,
      required String? firstName,
      required String? lastName,
      required int? idOrganization,
      required String? function,
      required List<dynamic>? userProjectPermissions}) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.register,
        params: {
          'email': email,
          'password': password,
          'firstname': firstName,
          'lastname': lastName,
          'userProjectPermissions': userProjectPermissions,
          'organizationId': idOrganization,
          'function': function,
        },
        options: Options(method: Method.patch.name),
      );
      print(response);
      return UserModel.fromJson(response['data']);
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<dynamic?> sendValidationCode({
    required String email,
    required String? password,
  }) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.sendActivationCode,
        params: {
          'email': email,
          'password': password,
        },
        options: Options(method: Method.post.name),
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<dynamic?> validateActivationCode({
    required String email,
    required int? activationCode,
  }) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.validateActivationCode,
        params: {
          'email': email,
          'activationCode': activationCode,
        },
        options: Options(method: Method.post.name),
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }


@override
Future<UserModel?> updateUser({
  required String? firstName,
  required String? lastName,
  required int? organizationId,
  required String? function,
  List<dynamic>? userProjectPermissions,
  bool isActive = true,
}) async {
  try {
    final Map<String, dynamic> response = await injector<NetworkCall>().request(
      AppServiceApi.updateUser, // <-- keep your real endpoint here
params: {
  // ✅ match backend DTO keys EXACTLY
  'firstname': firstName?.trim(),
  'lastname': lastName?.trim(),
  'function': function?.trim(),
  'organizationId': organizationId,
  'userProjectPermissions': userProjectPermissions ?? [],
  'isActive': isActive ?? true,
},
      options: Options(method: Method.patch.name), // or PATCH depending on your API
    );

    // adapt to your API shape
    return UserModel.fromJson(response['data']);
  } catch (e) {
    rethrow;
  }
}
}
