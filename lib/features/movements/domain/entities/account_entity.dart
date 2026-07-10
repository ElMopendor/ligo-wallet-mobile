import 'package:equatable/equatable.dart';

class AccountEntity extends Equatable {
  const AccountEntity({
    required this.id,
    required this.currency,
    required this.availableBalance,
  });

  final String id;
  final String currency;
  final double availableBalance;

  @override
  List<Object?> get props => [id, currency, availableBalance];
}
