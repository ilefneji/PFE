import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:constructionflutter/app/features/reserves/domain/models/task_reserve_model.dart';
import 'package:dio/dio.dart';
import 'package:constructionflutter/app/features/activity/data/models/activity.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/reserve_model.dart';
import 'reserve_client.dart';

class ReserveDataSourceImpl implements ReserveDataSource {
  @override
  Future<Map<String, dynamic>> addReserve(ReserveModel project) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createReserve,
        params: project.toJson(),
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
  Future<List<ReserveModel>?> getAllReservesById(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getReserveByProjectId(id: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<ReserveModel>? projectModels =
          ReserveModelMapper.transformToModel(response['data']);
      return projectModels;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<List<TaskReserveModel>?> getTasks() async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getTasks,
        options: Options(
          method: Method.get.name,
        ),
      );

      if (response['data'] == null) return [];

      final List<dynamic> tasksData = response['data'] as List<dynamic>;
      final List<TaskReserveModel> tasks =
          tasksData.map((taskData) => TaskReserveModel.fromJson(taskData)).toList();
      return tasks;
    } catch (error) {
      rethrow;
    }
  }
}
