enum MovementType {
  income,
  outcome;

  factory MovementType.fromValue(String value) {
    switch (value) {
      case 'INCOME':
        return MovementType.income;

      case 'OUTCOME':
        return MovementType.outcome;

      default:
        throw UnsupportedError('Unknown MovementType: $value');
    }
  }
}
