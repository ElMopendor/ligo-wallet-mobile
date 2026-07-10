part of 'transfer_intent_cubit.dart';

sealed class TransferIntentState extends Equatable {
  const TransferIntentState();

  @override
  List<Object?> get props => [];
}

class TransferIntentInitial extends TransferIntentState {
  const TransferIntentInitial();
}

class TransferIntentLoading extends TransferIntentState {
  const TransferIntentLoading();
}

class TransferIntentSuccess extends TransferIntentState {
  const TransferIntentSuccess(this.receiver);

  final PublicUserEntity receiver;

  @override
  List<Object?> get props => [receiver];
}

class TransferIntentFailure extends TransferIntentState {
  const TransferIntentFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
