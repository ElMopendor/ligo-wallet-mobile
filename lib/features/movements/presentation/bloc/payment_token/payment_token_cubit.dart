import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/payment_token_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_my_payment_token_usecase.dart';

part 'payment_token_state.dart';

class PaymentTokenCubit extends Cubit<PaymentTokenState> {
  PaymentTokenCubit({required this.getMyPaymentTokenUseCase})
    : super(const PaymentTokenInitial());

  final GetMyPaymentTokenUseCase getMyPaymentTokenUseCase;

  Future<void> load() async {
    emit(const PaymentTokenLoading());

    final result = await getMyPaymentTokenUseCase(const NoParams());

    result.fold(
      (failure) => emit(PaymentTokenFailure(failure.message)),
      (paymentToken) => emit(PaymentTokenSuccess(paymentToken)),
    );
  }
}
