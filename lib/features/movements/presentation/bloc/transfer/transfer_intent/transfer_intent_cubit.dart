import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_counterparty_by_movement_usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_receiver_by_payment_token_usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_user_by_phone_usecase.dart';

part 'transfer_intent_state.dart';

class TransferIntentCubit extends Cubit<TransferIntentState> {
  TransferIntentCubit({
    required this.findUserByPhoneUseCase,
    required this.findCounterpartyByMovementUseCase,
    required this.findReceiverByPaymentTokenUseCase,
  }) : super(const TransferIntentInitial());

  final FindUserByPhoneUseCase findUserByPhoneUseCase;
  final FindCounterpartyByMovementUseCase findCounterpartyByMovementUseCase;
  final FindReceiverByPaymentTokenUseCase findReceiverByPaymentTokenUseCase;

  Future<void> findReceiverByPhone(String phoneNumber) async {
    emit(const TransferIntentLoading());

    final result = await findUserByPhoneUseCase(
      FindUserByPhoneParams(phoneNumber),
    );

    result.fold(
      (failure) => emit(TransferIntentFailure(failure.message)),
      (user) => emit(TransferIntentSuccess(user)),
    );
  }

  Future<void> findCounterpartyByMovementId(String movementId) async {
    emit(const TransferIntentLoading());
    final result = await findCounterpartyByMovementUseCase(
      FindCounterpartyByMovementParams(movementId),
    );
    result.fold(
      (failure) => emit(TransferIntentFailure(failure.message)),
      (user) => emit(TransferIntentSuccess(user)),
    );
  }

  Future<void> findReceiverByPaymentToken(String token) async {
    emit(const TransferIntentLoading());

    final result = await findReceiverByPaymentTokenUseCase(
      FindReceiverByPaymentTokenParams(token),
    );

    result.fold(
      (failure) => emit(TransferIntentFailure(failure.message)),
      (receiver) => emit(TransferIntentSuccess(receiver)),
    );
  }
}
