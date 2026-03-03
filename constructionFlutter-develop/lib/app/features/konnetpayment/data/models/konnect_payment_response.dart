
class KonnectPaymentData {
  final String payUrl;
  final String paymentRef;

  KonnectPaymentData({
    required this.payUrl,
    required this.paymentRef,
  });

  factory KonnectPaymentData.fromJson(Map<String, dynamic> json) {
    return KonnectPaymentData(
      payUrl: json['payUrl'] ?? '',
      paymentRef: json['paymentRef'] ?? '',
    );
  }
}
