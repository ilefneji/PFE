import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:constructionflutter/app/core/core.dart';
import 'package:constructionflutter/app/core/helpers/helpers.dart';

import '../../../../config/konnect_config.dart';
import '../models/konnect_payment_request.dart';
import '../models/konnect_payment_response.dart';
import 'konnect_payment_client.dart';

class KonnectPaymentClientImpl implements KonnectPaymentClient {
  final NetworkCall _networkCall;

  KonnectPaymentClientImpl({
    required NetworkCall networkCall,

  }) : _networkCall = networkCall;
  @override
  Future<Either<Failure, KonnectPaymentData>> initiatePayment(KonnectPaymentRequest request) async {
    try {
      final response = await _networkCall.request(
        '${KonnectConfig.apiBaseUrl}/payments/init-payment',
        params: request.toJson(),
        options: Options(
          method: Method.post.name,
          headers: {
            'x-api-key': KonnectConfig.apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      final paymentResponse = KonnectPaymentData.fromJson(response);

      if (paymentResponse.payUrl!= null && paymentResponse.paymentRef != null) {
        return Right(paymentResponse);
      } else {
        return Left(ServerFailure(message:  'Payment initialization failed'));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on DioError catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Network error occurred'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPaymentStatus(String paymentRef) async {
    try {
      final response = await _networkCall.request(
        '${KonnectConfig.apiBaseUrl}/payments/verify-payment/$paymentRef',
        options: Options(
          method: Method.get.name,
          headers: {
            'x-api-key': KonnectConfig.apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      // Check payment status from response
      final success = response['success'] ?? false;
      final status = response['data']?['status'] ?? '';

      // Payment is successful if status is 'PAID' or 'CONFIRMED'
      return Right(success && (status == 'PAID' || status == 'CONFIRMED'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on DioError catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Network error occurred'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
