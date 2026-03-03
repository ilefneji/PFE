import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/lot_model.dart';
import 'lot_client.dart';

class LotDataSourceImpl implements LotDataSource {


  @override
  Future<Map<String, dynamic>> addLot(LotModel lot) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createProject,
        params: lot.toJson(),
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
  Future<Map<String, dynamic>> updateLot(LotModel lot) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.updateSubProject(id: lot.id!),
        params: lot.toJson(),
        options: Options(
          method: Method.patch.name,
        ),
      );
      print(response);
      return response;
    } catch (error) {
      rethrow;
    }
  }
  @override
  Future<List<LotModel>?> getAllLotsById(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getProjectById(id: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<LotModel>? projectModels = LotModelMapper.transformToModel(response['data']['children']);
      return projectModels;
    } catch (error) {
      rethrow;
    }
  }

}
