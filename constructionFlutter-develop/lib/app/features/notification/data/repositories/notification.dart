import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../models/notification.dart';


abstract class NotificationRepository {

  Future<Either<Failure, String>> getCountNotificationByUserId(int userId);
  Future<Either<Failure, List<NotificationModel>?>> getAllNotificationByUserId(int userId);
  Future<Either<Failure, bool>> markNotificationsAsRead(int userId);
  Future<Either<Failure,bool>> acceptProjectInvite(int userId, int projectId);
  Future<Either<Failure, bool>> rejectProjectInvite(int userId, int projectId);


}
