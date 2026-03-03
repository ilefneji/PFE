import 'package:dartz/dartz.dart';
import '../models/konnect_payment_request.dart';
import '../models/konnect_payment_response.dart';
import '../../../../core/network/failures.dart';

abstract class KonnectPaymentClient {
  /// Initiates a payment request to Konnect API
  /// 
  /// Returns [KonnectPaymentResponse] with payment URL if successful
  /// or [Failure] if an error occurs
  Future<Either<Failure, KonnectPaymentData>> initiatePayment(KonnectPaymentRequest request);
  
  /// Verifies the status of a payment
  /// 
  /// [paymentRef] is the reference returned from the initial payment request
  /// Returns true if payment is successful, false otherwise
  Future<Either<Failure, bool>> verifyPaymentStatus(String paymentRef);
}
