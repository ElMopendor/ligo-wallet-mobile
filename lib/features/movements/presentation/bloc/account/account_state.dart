part of 'account_cubit.dart';

enum AccountStatus { initial, loading, success, failure }

class AccountState extends Equatable {
  const AccountState({
    this.status = AccountStatus.initial,
    this.account,
    this.showBalance = true,
    this.message,
  });

  final AccountStatus status;
  final AccountEntity? account;
  final bool showBalance;
  final String? message;

  bool get isLoading {
    return status == AccountStatus.initial || status == AccountStatus.loading;
  }

  AccountState copyWith({
    AccountStatus? status,
    AccountEntity? account,
    bool? showBalance,
    String? message,
    bool clearMessage = false,
  }) {
    return AccountState(
      status: status ?? this.status,
      account: account ?? this.account,
      showBalance: showBalance ?? this.showBalance,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, account, showBalance, message];
}
