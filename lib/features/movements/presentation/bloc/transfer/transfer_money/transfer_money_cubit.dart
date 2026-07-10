import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/transfer_money_usecase.dart';

part 'transfer_money_state.dart';

class TransferMoneyCubit extends Cubit<TransferMoneyState> {
  TransferMoneyCubit({required this.transferMoneyUseCase})
    : super(const TransferMoneyState());

  final TransferMoneyUseCase transferMoneyUseCase;

  void amountChanged(String value) {
    emit(
      state.copyWith(
        amount: value,
        status: TransferMoneyStatus.initial,
        clearMessage: true,
      ),
    );
  }

  Future<void> transfer({required String receiverUserId}) async {
    if (!state.canContinue) return;

    emit(
      state.copyWith(
        status: TransferMoneyStatus.loading,
        clearMovement: true,
        clearMessage: true,
      ),
    );

    final result = await transferMoneyUseCase(
      TransferMoneyParams(
        receiverUserId: receiverUserId,
        amount: state.parsedAmount,
      ),
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: TransferMoneyStatus.failure,
            message: failure.message,
          ),
        );
      },
      (movement) {
        emit(
          state.copyWith(
            status: TransferMoneyStatus.success,
            movement: movement,
          ),
        );
      },
    );
  }
}
