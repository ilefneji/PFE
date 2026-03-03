import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/config.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/config_repository.dart';

class ConfigRepositoryImpl implements ConfigRepository {
  final ApiClient _apiClient;

  ConfigRepositoryImpl(this._apiClient);

  @override
  Future<Config?> getConfig() async {
    try {
      final response = await _apiClient.get('/config/default');
      
      if (response.statusCode == 200 && response.data != null) {
        return Config.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print('Error getting config: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error getting config: $e');
      return null;
    }
  }

  @override
  Future<bool> updateConfig(Config config) async {
    try {
      final response = await _apiClient.put(
        '/config/price-subscription',
        data: config.toJson(),
      );
      
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Error updating config: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error updating config: $e');
      return false;
    }
  }
  
  @override
  Future<List<SubscriptionModel>> getSubscriptions() async {
    try {
      final response = await _apiClient.get('/payment-history');
      
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> subscriptionsJson = response.data;
        return subscriptionsJson
            .map((json) => SubscriptionModel.fromJson(json))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      print('Error getting subscriptions: ${e.message}');
      return [];
    } catch (e) {
      print('Unexpected error getting subscriptions: $e');
      return [];
    }
  }

  @override
  Future<SubscriptionModel?> getSubscription(int id) async {
    try {
      final response = await _apiClient.get('/payment-history/$id');
      
      if (response.statusCode == 200 && response.data != null) {
        return SubscriptionModel.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print('Error getting subscription: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error getting subscription: $e');
      return null;
    }
  }


  @override
  Future<List<SubscriptionModel>> getSubscriptionHistory() async {
    try {
      final response = await _apiClient.get('/payment-history');
      print('Response status code: ${response.statusCode}');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> historyJson = response.data;
        return historyJson
            .map((json) => SubscriptionModel.fromJson(json))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      print('Error getting subscription history: ${e.message}');
      return [];
    } catch (e) {
      print('Unexpected error getting subscription history: $e');
      return [];
    }
  }
  
  @override
  Future<Uint8List?> downloadInvoice(int id) async {
    try {
      // Create a new Dio instance with bytes response type
      final dio = Dio(BaseOptions(
        baseUrl: ApiClient.baseUrl,
        responseType: ResponseType.bytes,
        headers: await _apiClient.getHeaders(),
      ));
      
      final response = await dio.get('/subscriptions/$id/invoice');
      
      if (response.statusCode == 200 && response.data != null) {
        // Return the PDF data as bytes
        return response.data as Uint8List;
      }
      return null;
    } on DioException catch (e) {
      print('Error downloading invoice: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error downloading invoice: $e');
      return null;
    }
  }
}
