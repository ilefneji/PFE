import 'dart:convert';

class KonnectPaymentRequest {
  final String receiverWalletId;
  final double amount;
  final String orderId;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String token;
  final String type;
  final String description;
  final List<String> acceptedPaymentMethods;
  final int lifespan;
  final bool checkoutForm;
  final bool addPaymentFeesToAmount;
  final String? webhook;
  final String? theme;
  final String? successUrl;
  final String? failUrl;
  final String? cancelUrl;

  KonnectPaymentRequest({
    required this.receiverWalletId,
    required this.amount,
    required this.orderId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.token = 'TND',
    this.type = 'immediate',
    this.description = 'Payment for services',
    this.acceptedPaymentMethods = const ['wallet', 'bank_card', 'e-DINAR'],
    this.lifespan = 10,
    this.checkoutForm = true,
    this.addPaymentFeesToAmount = true,
    this.webhook,
    this.theme = 'light',
    this.successUrl,
    this.failUrl,
    this.cancelUrl,
  });

  Map<String, dynamic> toJson() {
    // Convert amount to millimes/centimes (smallest currency unit) before sending to API
    // 1 TND = 1000 millimes, 1 EUR/USD = 100 centimes
    final int amountInSmallestUnit = (amount * 1000).round();
    
    final Map<String, dynamic> json = {
      'receiverWalletId': receiverWalletId,
      'token': token,
      'amount': amountInSmallestUnit, // Send as integer in smallest currency unit
      'type': type,
      'description': description,
      'acceptedPaymentMethods': acceptedPaymentMethods,
      'lifespan': lifespan,
      'checkoutForm': checkoutForm,
      'addPaymentFeesToAmount': addPaymentFeesToAmount,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'email': email,
      'orderId': orderId,
    };
    
    // Add optional fields if they are provided
    if (webhook != null) json['webhook'] = webhook;
    if (theme != null) json['theme'] = theme;
    if (successUrl != null) json['successUrl'] = successUrl;
    if (failUrl != null) json['failUrl'] = failUrl;
    if (cancelUrl != null) json['cancelUrl'] = cancelUrl;
    
    return json;
  }

  String toJsonString() => jsonEncode(toJson());
}
