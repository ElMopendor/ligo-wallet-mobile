import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/payment_token_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';

abstract class PaymentTokenRepository {
  Future<Either<Failure, PaymentTokenEntity>> getMyPaymentToken();
  Future<Either<Failure, PublicUserEntity>> findReceiverByToken(String token);
}
