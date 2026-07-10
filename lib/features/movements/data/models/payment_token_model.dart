import 'package:ligo_wallet_app/features/movements/domain/entities/payment_token_entity.dart';

import 'public_user_model.dart';

class PaymentTokenModel extends PaymentTokenEntity {
  const PaymentTokenModel({required super.token, required super.receiver});

  factory PaymentTokenModel.fromJson(Map<String, dynamic> json) {
    return PaymentTokenModel(
      token: json['token'] as String,
      receiver: PublicUserModel.fromJson(
        json['receiver'] as Map<String, dynamic>,
      ),
    );
  }
}
