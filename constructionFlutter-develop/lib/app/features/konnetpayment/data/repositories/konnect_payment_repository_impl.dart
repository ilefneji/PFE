import 'package:dartz/dartz.dart';
import '../../../../core/network/failures.dart';
import '../data_sources/konnect_payment_client.dart';
import '../models/konnect_payment_request.dart';
import '../models/konnect_payment_response.dart';
import 'konnect_payment_repository.dart';

class KonnectPaymentRepositoryImpl implements KonnectPaymentRepository {
  final KonnectPaymentClient _konnectPaymentClient;

  KonnectPaymentRepositoryImpl({
    required KonnectPaymentClient konnectPaymentClient,
  }) : _konnectPaymentClient = konnectPaymentClient;

  @override
  Future<Either<Failure, KonnectPaymentData>> initiatePayment(KonnectPaymentRequest request) {
    return _konnectPaymentClient.initiatePayment(request);
  }

  @override
  Future<Either<Failure, bool>> verifyPaymentStatus(String paymentRef) {
    return _konnectPaymentClient.verifyPaymentStatus(paymentRef);
  }
}
