import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/zone_model.dart';
import 'zone_client.dart';

class ZoneDataSourceImpl implements ZoneDataSource {


  @override
  Future<Map<String, dynamic>> addZone(ZoneModel ZoneModel) async {
    try {
      print(ZoneModel.toJson());
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createZone,
        params: ZoneModel.toJson(),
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
  Future<List<ZoneModel>?> getAllZoneByProjectId(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getZonesByProjectId(id: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<ZoneModel>? ZoneModels = ZoneModelMapper.transformToModel(response['data']);
      return ZoneModels;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> deleteZone(int id) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.deleteZone(id: id),
        options: Options(
          method: Method.delete.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }
}
