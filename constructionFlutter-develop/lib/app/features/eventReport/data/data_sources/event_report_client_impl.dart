import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../../../events/data/models/control_rapport_model.dart';
import '../../../events/data/models/pv_model.dart';
import 'event_report _client.dart';

class EventRapportDataSourceImpl implements EventRapportDataSource {



  @override
  Future<List<EventRapportModel>?> getAllRapportByProjectId(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getAllPvsByProjectId(projectId: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<EventRapportModel>? eventRapportModels = EventRapportModelMapper.transformToModel(response['data']);
      return eventRapportModels;
    } catch (error) {
      rethrow;
    }
  }
  @override
  Future<List<PvModel>?> getAllPvCommentByProjectId(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getAllPvCommentByProjectId(projectId: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<PvModel>? eventRapportModels = PvModelMapper.transformToModel(response['data']);
      return eventRapportModels;
    } catch (error) {
      rethrow;
    }
  }

}
