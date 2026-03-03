import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:constructionflutter/app/features/settings/data/data_sources/settings_client.dart';
import 'package:dio/dio.dart';

import '../../../login/data/models/user.dart'; // ✅ Organization
import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';

class SettingsDataSourceImpl implements SettingsDataSource {
  @override
  Future<dynamic?> changePassword({
    required String oldPassword,
    required String newPassword,
    required int userId,
  }) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.changePassword,
        params: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'userId': userId,
        },
        options: Options(method: Method.post.name),
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<dynamic?> updateImageProfile({
    required int userId,
    required int imageId,
  }) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.updateImage,
        params: {'userId': userId, 'imageId': imageId},
        options: Options(method: Method.post.name),
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<dynamic?> deleteUser({
    required int userId,
  }) async {
    try {
      final Map<String, dynamic> response =
          await injector<NetworkCall>().request(
        AppServiceApi.deactivateAccount(id: userId),
        params: {},
        options: Options(method: Method.post.name),
      );

      return response;
    } catch (error) {
      rethrow;
    }
  }

@override
Future<dynamic?> getOrganizations() async {
  final response = await injector<NetworkCall>().request(
    AppServiceApi.getOrganizations,
    params: {},
    options: Options(method: Method.get.name),
  );
  return response;
}

}