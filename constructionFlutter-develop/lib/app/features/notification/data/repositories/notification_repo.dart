import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../data_sources/notification_client_impl.dart';
import '../models/notification.dart';
import 'notification.dart';

class NotificationRepoImpl implements NotificationRepository {
  NetworkInfo networkInfo;
  NotificationDataSourceImpl notificationDataSource;

  NotificationRepoImpl({
    required this.networkInfo,
    required this.notificationDataSource,
  });

  @override
  Future<Either<Failure, List<NotificationModel>?>> getAllNotificationByUserId(
          int userId) =>
      FailureHelper.instance(
        method: () async =>
            await notificationDataSource.getAllNotificationByUserId(userId),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, String>> getCountNotificationByUserId(int userId) =>
      FailureHelper.instance(
        method: () async =>
            await notificationDataSource.getCountNotificationByUserId(userId),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, bool>> acceptProjectInvite(int userId , int projectId) => FailureHelper.instance(
        method: () async =>
            await notificationDataSource.acceptProjectInvite(userId, projectId),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, bool>> rejectProjectInvite (int userId,int projectId) =>
      FailureHelper.instance(
        method: () async =>
            await notificationDataSource.rejectProjectInvite(userId, projectId),
        networkInfo: networkInfo,
      );
      
  @override
  Future<Either<Failure, bool>> markNotificationsAsRead(int userId) =>
      FailureHelper.instance(
        method: () async =>
            await notificationDataSource.markNotificationsAsRead(userId),
        networkInfo: networkInfo,
      );
}
