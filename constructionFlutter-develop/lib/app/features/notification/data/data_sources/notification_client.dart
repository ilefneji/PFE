


import '../models/notification.dart';

abstract class NotificationDataSource {

  Future<List<NotificationModel?>?> getAllNotificationByUserId(int userId);
  Future<String> getCountNotificationByUserId(int userId);
  Future<bool> markNotificationsAsRead(int userId);

  Future<bool> acceptProjectInvite(int userId, int projectId);
  Future<bool> rejectProjectInvite(int userId, int projectId);


}
