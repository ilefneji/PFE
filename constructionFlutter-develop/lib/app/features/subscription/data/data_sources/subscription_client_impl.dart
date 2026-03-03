import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/subscription_model.dart';
import 'subscription_client.dart';

class SubscriptionDataSourceImpl implements SubscriptionDataSource {
  @override
  Future<List<SubscriptionModel>?> getSubscriptionsByProjectId(int idProject,int organizationId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getSubscriptionsByProjectId(idProject , organizationId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<SubscriptionModel>? subscriptionsList = SubscriptionModelMapper.transformToModel(response['data']);
      return subscriptionsList;
    } catch (error) {
      rethrow;
    }
  }
  
  @override
  Future<List<SubscriptionModel>?> getSubscriptionsByUserId(int userId,int organizationId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getSubscriptionsByUserId(userId,organizationId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<SubscriptionModel>? subscriptionsList = SubscriptionModelMapper.transformToModel(response['data']);
      return subscriptionsList;
    } catch (error) {
      rethrow;
    }
  }
  @override
  Future<Map<String, dynamic>> paidSubscription(int idSubscription,String konnectIdPaiment , List<int> userIds)  async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.updateSubscription(id: idSubscription),
        params: {  'status': 'paid', 'konnectIdPaiment': konnectIdPaiment , "userIds" : userIds },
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
  Future<Map<String, dynamic>> downloadInvoice(int idSubscription)  async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.downloadInvoiceBySub(idSubscription),
        options: Options(
          method: Method.get.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

}
