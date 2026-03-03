import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/konnect_config.dart';
import '../../../../core/widgets/custom_button.dart';
import '../manager/konnect_payment_controller.dart';
import 'konnect_payment_webview.dart';

class KonnectPaymentForm extends StatefulWidget {
  final double amount;
  final String orderId;
  final Function(bool) onPaymentComplete;

  const KonnectPaymentForm({
    Key? key,
    required this.amount,
    required this.orderId,
    required this.onPaymentComplete,
  }) : super(key: key);

  @override
  State<KonnectPaymentForm> createState() => _KonnectPaymentFormState();
}

class _KonnectPaymentFormState extends State<KonnectPaymentForm> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  final KonnectPaymentController _paymentController = Get.find<KonnectPaymentController>();

  // Use wallet ID from config
  final String _receiverWalletId = KonnectConfig.walletId;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _initiatePayment() async {
    if (_formKey.currentState!.validate()) {
      final result = await _paymentController.initiatePayment(
        userIds:  [],

        receiverWalletId: _receiverWalletId,
        amount: widget.amount,
        orderId: widget.orderId,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
        token: 'TND',
        type: 'immediate',
        description: 'Payment for services - Order: ${widget.orderId}',
        acceptedPaymentMethods: ['wallet', 'bank_card', 'e-DINAR'],
        lifespan: 10,
        checkoutForm: true,
        addPaymentFeesToAmount: true,
        theme: 'light',
      );

      if (result && _paymentController.paymentUrl.value != null) {
        await Get.to(
          () => KonnectPaymentWebView(
            userIds :[] ,
            subscriptionId: 1,
            paymentUrl: _paymentController.paymentUrl.value!,
            paymentRef: _paymentController.paymentRef.value!,
            onPaymentComplete: widget.onPaymentComplete,
          ),
        );
      } else {
        Get.snackbar(
          'Error',
          _paymentController.error.value ?? 'Failed to initiate payment',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Payment Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount: ${widget.amount.toStringAsFixed(2)} TND',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'First Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your first name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Last Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your last name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!GetUtils.isEmail(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                Obx(() => _paymentController.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          title: 'Pay Now',
                          onPressed: _initiatePayment,
                        ),
                      )),
              ],
            ),
          ),
        ),
      ),
    );
}
