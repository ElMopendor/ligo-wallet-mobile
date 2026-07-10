import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_my_account_usecase.dart';

part 'account_state.dart';

class AccountCubit extends Cubit<AccountState> {
  AccountCubit({required this.getMyAccountUseCase})
    : super(const AccountState());

  final GetMyAccountUseCase getMyAccountUseCase;

  Future<void> loadAccount() async {
    emit(state.copyWith(status: AccountStatus.loading, clearMessage: true));

    final result = await getMyAccountUseCase(const NoParams());

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: AccountStatus.failure,
            message: failure.message,
          ),
        );
      },
      (account) {
        emit(
          state.copyWith(
            status: AccountStatus.success,
            account: account,
            clearMessage: true,
          ),
        );
      },
    );
  }

  Future<void> toggleBalance() async {
    final wasLoading = state.status == AccountStatus.loading;
    final shouldShowBalance = !state.showBalance;

    emit(state.copyWith(showBalance: shouldShowBalance));

    if (shouldShowBalance && !wasLoading) {
      await loadAccount();
    }
  }
}
