import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get_it/get_it.dart';
import '../../../home/home.dart';
import '../../../subscription/presentation/manager/controllers/subscription_controller.dart';
import '../manager/konnect_payment_controller.dart';

class KonnectPaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final String paymentRef;
  final Function(bool) onPaymentComplete;
  final int? subscriptionId;
  final List<int> userIds;

  const KonnectPaymentWebView({
    required this.paymentUrl,
    required this.paymentRef,
    required this.onPaymentComplete,
    required this.userIds,
    this.subscriptionId,
    super.key,
  });

  @override
  State<KonnectPaymentWebView> createState() => _KonnectPaymentWebViewState();
}

class _KonnectPaymentWebViewState extends State<KonnectPaymentWebView> {
  late WebViewController _webViewController;
  final KonnectPaymentController _paymentController =
      Get.find<KonnectPaymentController>();
  bool _isLoading = true;
  bool _paymentProcessed = false; // Flag to prevent multiple payment processing

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
              });
            }
          },
          onPageFinished: (String url) async {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }

            print('WebView finished loading URL: $url'); // Debug log
            
            // More specific success URL detection to avoid false positives
            bool isSuccessUrl = (url.contains('success') || url.contains('payment_success')) && 
                               !url.contains('fail') && !url.contains('error') && !url.contains('cancel');
            
            bool isFailureUrl = url.contains('fail') || url.contains('cancel') || url.contains('error');

            // Check if the URL contains success indicators
            if (isSuccessUrl && !_paymentProcessed) {
              print('Payment success detected for URL: $url');
              _paymentProcessed = true; // Set flag immediately to prevent multiple executions
              
              try {
                _showMessage('Paiement réussi', true);
                
                // Add a small delay to ensure UI updates
                await Future.delayed(const Duration(milliseconds: 500));
                
                if (widget.subscriptionId != null) {
                  print('Processing subscription payment for ID: ${widget.subscriptionId}');
                  await Get.find<SubscriptionController>().paidSubscription(
                      context,
                      widget.subscriptionId!,
                      _paymentController.paymentRef.value ?? '',
                      widget.userIds);
                } else {
                  print('Processing user payment with ref: ${_paymentController.paymentRef.value}');
                  await Get.find<UserController>()
                      .updatePayment(_paymentController.paymentRef.value ?? "", context);
                }
                
                // Notify that payment was successful
                widget.onPaymentComplete(true);
                
                // Add delay before closing to ensure all operations complete
                await Future.delayed(const Duration(milliseconds: 1000));
                if (mounted) {
                  Get.back();
                }
              } catch (e) {
                print('Error processing payment success: $e');
                _paymentProcessed = false; // Reset flag on error to allow retry
                _showMessage('Erreur lors du traitement du paiement: $e', false);
                widget.onPaymentComplete(false);
              }
            } else if (isFailureUrl && !_paymentProcessed) {
              print('Payment failure detected for URL: $url');
              _paymentProcessed = true; // Set flag to prevent multiple executions
              _showMessage('Échec du paiement', false);
              widget.onPaymentComplete(false);
              
              // Add delay before closing
              await Future.delayed(const Duration(milliseconds: 500));
              if (mounted) {
                Get.back();
              }
            }
          },
          onNavigationRequest: (NavigationRequest request) =>
              NavigationDecision.navigate,
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _showMessage(String message, bool isSuccess) {
    if (mounted) {
      Get.snackbar(
        isSuccess ? 'Succès' : 'Erreur',
        message,
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _webViewController),
            // Red circle with X icon in top right corner
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () {
                  Get.back();
                  Get.back();
                  Get.find<SubscriptionController>().refreshData();
                },
                child: Container(
                  height: 25,
                  width: 25,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child:
                        const Icon(Icons.close, color: Colors.white, size: 17),
                  ),
                ),
              ),
            ),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      );
}
