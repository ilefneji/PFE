/// Enum representing different payment methods
enum PaymentMethod {
  konnect,
  poste,
  voucher,
  none;

  /// Get the display name of the payment method
  String get displayName {
    switch (this) {
      case PaymentMethod.konnect:
        return 'Konnect';
      case PaymentMethod.poste:
        return 'Poste';
      case PaymentMethod.voucher:
        return 'Code Voucher';
      case PaymentMethod.none:
        return '';
    }
  }

  /// Get the asset path for the payment method icon
  String get iconPath {
    switch (this) {
      case PaymentMethod.konnect:
        return 'assets/images/logo_konnect.svg';
      case PaymentMethod.poste:
        return 'assets/images/post_tn.png';
      case PaymentMethod.voucher:
        return 'assets/images/voucher.png';
      case PaymentMethod.none:
        return '';
    }
  }

  /// Convert from string to enum
  static PaymentMethod fromString(String value) => PaymentMethod.values.firstWhere(
      (method) => method.displayName.toLowerCase() == value.toLowerCase(),
      orElse: () => PaymentMethod.none,
    );
}
