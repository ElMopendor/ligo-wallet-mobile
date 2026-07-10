part of 'transfer_money_cubit.dart';

enum TransferMoneyStatus { initial, loading, success, failure }

class TransferMoneyState extends Equatable {
  const TransferMoneyState({
    this.amount = '',
    this.status = TransferMoneyStatus.initial,
    this.movement,
    this.message,
  });

  final String amount;
  final TransferMoneyStatus status;
  final MovementEntity? movement;
  final String? message;

  double get parsedAmount {
    return double.tryParse(amount) ?? 0;
  }

  bool get canContinue {
    return parsedAmount > 0 && status != TransferMoneyStatus.loading;
  }

  TransferMoneyState copyWith({
    String? amount,
    TransferMoneyStatus? status,
    MovementEntity? movement,
    String? message,
    bool clearMovement = false,
    bool clearMessage = false,
  }) {
    return TransferMoneyState(
      amount: amount ?? this.amount,
      status: status ?? this.status,
      movement: clearMovement ? null : movement ?? this.movement,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [amount, status, movement, message];
}
