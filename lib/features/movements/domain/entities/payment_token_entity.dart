import 'package:equatable/equatable.dart';

import 'public_user_entity.dart';

class PaymentTokenEntity extends Equatable {
  const PaymentTokenEntity({required this.token, required this.receiver});

  final String token;
  final PublicUserEntity receiver;

  @override
  List<Object?> get props => [token, receiver];
}
