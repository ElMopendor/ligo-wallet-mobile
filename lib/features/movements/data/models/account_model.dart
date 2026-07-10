import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';

class AccountModel extends AccountEntity {
  const AccountModel({
    required super.id,
    required super.currency,
    required super.availableBalance,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'] as String,
      currency: json['currency'] as String,
      availableBalance: double.parse(json['availableBalance'].toString()),
    );
  }
}
