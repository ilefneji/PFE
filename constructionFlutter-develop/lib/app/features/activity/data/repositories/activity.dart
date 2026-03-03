import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../../activity.dart';
import '../models/task.dart';


abstract class ActivityRepository {

  Future<Either<Failure, Map<String, dynamic>>> addActivity(ActivityModel activityModel);
  Future<Either<Failure, Map<String, dynamic>>> updateActivity(int activityId, ActivityModel activityModel);
  Future<Either<Failure, List<TaskModel>?>> getAllTasks();
  Future<Either<Failure, List<ActivityModel>?>> getAllActivityByProjectId(int idProject);


}
