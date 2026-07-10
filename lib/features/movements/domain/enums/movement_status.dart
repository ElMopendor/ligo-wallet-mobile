enum MovementStatus {
  pending,
  completed,
  failed,
  cancelled;

  factory MovementStatus.fromValue(String value) {
    switch (value) {
      case 'PENDING':
        return MovementStatus.pending;

      case 'COMPLETED':
        return MovementStatus.completed;

      case 'FAILED':
        return MovementStatus.failed;

      case 'CANCELLED':
        return MovementStatus.cancelled;

      default:
        throw UnsupportedError('Unknown MovementStatus: $value');
    }
  }
}
