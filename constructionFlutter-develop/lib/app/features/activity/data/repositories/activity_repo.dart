import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../data_sources/activity_client_impl.dart';
import '../models/activity.dart';
import '../models/task.dart';
import 'activity.dart';

class ActivityRepoImpl implements  ActivityRepository {
  NetworkInfo networkInfo;
  ActivityDataSourceImpl activityDataSource;

  ActivityRepoImpl({
    required this.networkInfo,
    required this.activityDataSource,
  });



  @override
  Future<Either<Failure, Map<String, dynamic>>> addActivity(ActivityModel activityModel) => FailureHelper.instance(
        method: () async => await activityDataSource.addActivity(activityModel),
        networkInfo: networkInfo,
      );
      
  @override
  Future<Either<Failure, Map<String, dynamic>>> updateActivity(int activityId, ActivityModel activityModel) => FailureHelper.instance(
        method: () async => await activityDataSource.updateActivity(activityId, activityModel),
        networkInfo: networkInfo,
      );
  @override
  Future<Either<Failure, List<TaskModel>?>> getAllTasks() => FailureHelper.instance(
    method: () async => await activityDataSource.getAllTasks(),
    networkInfo: networkInfo,
  );

  @override
  Future<Either<Failure, List<ActivityModel>?>> getAllActivityByProjectId(int idProject) => FailureHelper.instance(
    method: () async => await activityDataSource.getAllActivityByProjectId(idProject),
    networkInfo: networkInfo,
  );
}
