import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/notification.dart';
import 'notification_client.dart';

class NotificationDataSourceImpl implements NotificationDataSource {



  @override
  Future<List<NotificationModel>?> getAllNotificationByUserId(int userId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getAllNotificationsByUserId(id: userId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<NotificationModel>? notificationList = NotificationModelMapper.transformToModel(response['data']);
      return notificationList;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<String> getCountNotificationByUserId(int userId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getCountNotificationsByUserId(id: userId),
        options: Options(
          method: Method.get.name,
        ),
      );
      return response['count'].toString();
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<bool> acceptProjectInvite(int userId, int projectId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.acceptProjectInviteByUserIdProjectId(idUser: userId, idProject: projectId),
        options: Options(
          method: Method.patch.name,
        ),
      );
      return true;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<bool> rejectProjectInvite(int userId, int projectId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.rejectProjectInviteByUserIdProjectId(idUser: userId, idProject: projectId),
        options: Options(
          method: Method.patch.name,
        ),
      );
      return true;
    } catch (error) {
      rethrow;
    }
  }
  
  @override
  Future<bool> markNotificationsAsRead(int userId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.markNotificationsAsRead(userId: userId),
        options: Options(
          method: Method.patch.name,
        ),
      );
      return true;
    } catch (error) {
      rethrow;
    }
  }

}
