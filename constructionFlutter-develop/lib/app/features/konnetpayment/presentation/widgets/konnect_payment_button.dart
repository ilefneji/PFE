import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/custom_button.dart';

/// A reusable button widget to initiate Konnect payment
class KonnectPaymentButton extends StatelessWidget {
  /// The amount to be paid
  final double amount;
  
  /// The order ID for the payment
  final String orderId;
  
  /// Callback function called when payment is complete
  /// The boolean parameter indicates whether the payment was successful
  final Function(bool) onPaymentComplete;
  
  /// Button text
  final String text;
  
  /// Button width
  final double? width;

  const KonnectPaymentButton({
    required this.amount, required this.orderId, required this.onPaymentComplete, super.key,
    this.text = 'Pay with Konnect',
    this.width,
  });

  @override
  Widget build(BuildContext context) => CustomButton(
      title: text,
      width: width,
      onPressed: () {
        Get.toNamed(
          AppRoutes.KONNECT_PAYMENT,
          arguments: {
            'amount': amount,
            'orderId': orderId,
            'onPaymentComplete': onPaymentComplete,
          },
        );
      },
    );
}
