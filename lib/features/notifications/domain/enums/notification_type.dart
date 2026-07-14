enum NotificationType {
  paymentReceived,
  unknown;

  factory NotificationType.fromValue(String? value) {
    return switch (value?.trim().toUpperCase()) {
      'PAYMENT_RECEIVED' => NotificationType.paymentReceived,
      _ => NotificationType.unknown,
    };
  }

  String get value {
    return switch (this) {
      NotificationType.paymentReceived => 'PAYMENT_RECEIVED',
      NotificationType.unknown => 'UNKNOWN',
    };
  }
}
