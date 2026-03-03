import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/activity.dart';
import '../models/task.dart';
import 'activity_client.dart';

class ActivityDataSourceImpl implements ActivityDataSource {


  @override
  Future<Map<String, dynamic>> addActivity(ActivityModel activityModel) async {
    try {
      print(activityModel.toJson());
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createActivity,
        params: activityModel.toJson(),
        options: Options(
          method: Method.post.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }
  
  @override
  Future<Map<String, dynamic>> updateActivity(int activityId, ActivityModel activityModel) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.updateActivity(id: activityId),
        params: activityModel.toJson(),
        options: Options(
          method: Method.patch.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<List<TaskModel>?> getAllTasks() async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getTasks,
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<TaskModel>? projectModels = TaskModelMapper.transformToModel(response['data']);
      return projectModels;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<List<ActivityModel>?> getAllActivityByProjectId(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getActivityByProjectId(id: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<ActivityModel>? activityModels = ActivityModelMapper.transformToModel(response['data']);
      return activityModels;
    } catch (error) {
      rethrow;
    }
  }

}
