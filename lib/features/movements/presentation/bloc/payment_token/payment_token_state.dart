part of 'payment_token_cubit.dart';

sealed class PaymentTokenState extends Equatable {
  const PaymentTokenState();

  @override
  List<Object?> get props => [];
}

class PaymentTokenInitial extends PaymentTokenState {
  const PaymentTokenInitial();
}

class PaymentTokenLoading extends PaymentTokenState {
  const PaymentTokenLoading();
}

class PaymentTokenSuccess extends PaymentTokenState {
  const PaymentTokenSuccess(this.paymentToken);

  final PaymentTokenEntity paymentToken;

  @override
  List<Object?> get props => [paymentToken];
}

class PaymentTokenFailure extends PaymentTokenState {
  const PaymentTokenFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
