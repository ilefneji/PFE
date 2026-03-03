import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:constructionflutter/app/features/reserves/domain/models/task_reserve_model.dart';
import 'package:dio/dio.dart';
import 'package:constructionflutter/app/features/activity/data/models/activity.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/gallery_model.dart';
import '../models/taskControl_model.dart';
import 'centrePartage_client.dart';

class CentrePartageDataSourceImpl implements CentrePartageDataSource {
  @override
  Future<List<GalleryModel>?> getGallery(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getGalleryByProjectId(id: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<GalleryModel>? galleryModels =
          GalleryModelMapper.transformToModel(response['data']);
      return galleryModels;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<List<ControlTaskModel>?> getReferences() async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getTasksControl,
        options: Options(
          method: Method.get.name,
        ),
      );

      if (response['data'] == null) return [];

      final List<dynamic> tasksData = response['data'] as List<dynamic>;
      final List<ControlTaskModel> tasks =
          tasksData.map((taskData) => ControlTaskModel.fromJson(taskData)).toList();
      return tasks;
    } catch (error) {
      rethrow;
    }
  }
}
