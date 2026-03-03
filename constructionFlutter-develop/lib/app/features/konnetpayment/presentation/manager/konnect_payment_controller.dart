import 'package:get/get.dart';
import '../../../../core/network/failures.dart';
import '../../data/models/konnect_payment_request.dart';
import '../../data/models/konnect_payment_response.dart';
import '../../data/repositories/konnect_payment_repository.dart';
import '../pages/konnect_payment_webview.dart';

class KonnectPaymentController extends GetxController {
  final KonnectPaymentRepository _repository;

  // Observable variables
  final isLoading = false.obs;
  final error = Rx<String?>(null);
  final paymentUrl = Rx<String?>(null);
  final paymentRef = Rx<String?>(null);
  final isPaymentSuccessful = false.obs;

  KonnectPaymentController({
    required KonnectPaymentRepository repository,
  }) : _repository = repository;

  /// Initiates a payment request to Konnect API
  Future<bool> initiatePayment({
    required String receiverWalletId,
    required double amount,
    required String orderId,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    String token = 'TND',
    String type = 'immediate',
    String description = 'Payment for services',
    List<String> acceptedPaymentMethods = const [
      'wallet',
      'bank_card',
      'e-DINAR'
    ],
    int lifespan = 10,
    bool checkoutForm = true,
    bool addPaymentFeesToAmount = true,
    String? webhook,
    String theme = 'light',
    String? successUrl,
    String? failUrl,
    String? cancelUrl,
    int? subscriptionId,
    required List<int> userIds,
  }) async {
    isLoading.value = true;
    error.value = null;
    paymentUrl.value = null;
    paymentRef.value = null;

    final request = KonnectPaymentRequest(
      receiverWalletId: receiverWalletId,
      amount: amount,
      orderId: orderId,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      token: token,
      type: type,
      description: description,
      acceptedPaymentMethods: acceptedPaymentMethods,
      lifespan: lifespan,
      checkoutForm: checkoutForm,
      addPaymentFeesToAmount: addPaymentFeesToAmount,
      webhook: webhook,
      theme: theme,
      successUrl: successUrl,
      failUrl: failUrl,
      cancelUrl: cancelUrl,
    );

    final result = await _repository.initiatePayment(request);

    return result.fold(
      (failure) {
        error.value = _mapFailureToMessage(failure);
        isLoading.value = false;
        return false;
      },
      (response) {
        paymentUrl.value = response.payUrl;
        paymentRef.value = response.paymentRef;

        // Automatically open the payment URL in WebView if available
        if (paymentUrl.value != null && paymentRef.value != null) {
          _openPaymentWebView(subscriptionId: subscriptionId, userIds: userIds);
        }
        isLoading.value = false;
        return true;
      },
    );
  }

  /// Verifies the status of a payment
  Future<bool> verifyPaymentStatus() async {
    if (paymentRef.value == null) {
      error.value = 'No payment reference available';
      return false;
    }

    isLoading.value = true;
    error.value = null;

    final result = await _repository.verifyPaymentStatus(paymentRef.value!);

    return result.fold(
      (failure) {
        error.value = _mapFailureToMessage(failure);
        isLoading.value = false;
        return false;
      },
      (isSuccessful) {
        isPaymentSuccessful.value = isSuccessful;
        isLoading.value = false;
        return isSuccessful;
      },
    );
  }

  /// Maps a failure to a user-friendly error message
  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message;
    } else {
      return 'An unexpected error occurred';
    }
  }

  /// Opens the payment URL in a WebView
  void _openPaymentWebView({int? subscriptionId, required List<int> userIds}) {
    // Import at the top of the file: import '../pages/konnect_payment_webview.dart';
    Get.to(
      () => KonnectPaymentWebView(
        userIds: userIds,
        paymentUrl: paymentUrl.value!,
        paymentRef: paymentRef.value!,
        subscriptionId: subscriptionId,
        onPaymentComplete: (bool success) {
          // Handle payment completion callback
          isPaymentSuccessful.value = success;
        },
      ),
    );
  }
}
