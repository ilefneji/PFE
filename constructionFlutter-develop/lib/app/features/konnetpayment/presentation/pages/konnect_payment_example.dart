import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/konnect_payment_button.dart';

/// Example screen showing how to integrate Konnect payment
/// This is just a demonstration and should be adapted to your specific use case
class KonnectPaymentExample extends StatelessWidget {
  const KonnectPaymentExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Payment Example'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Subscription Payment',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Premium Plan: 99.99 TND / month',
                style: TextStyle(
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 40),
              KonnectPaymentButton(
                amount: 99.99,
                orderId: 'SUB-${DateTime.now().millisecondsSinceEpoch}',
                onPaymentComplete: (success) {
                  if (success) {
                    Get.snackbar(
                      'Success',
                      'Payment completed successfully!',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                    );
                    // Handle successful payment (e.g., update subscription status)
                  } else {
                    Get.snackbar(
                      'Failed',
                      'Payment was not completed',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
                text: 'Subscribe Now',
                width: 200,
              ),
            ],
          ),
        ),
      ),
    );
}
