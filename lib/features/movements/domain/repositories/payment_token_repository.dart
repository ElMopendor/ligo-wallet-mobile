import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/payment_token_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';

/// Defines the contract for payment token operations.
///
/// Implementations are responsible for retrieving payment tokens and
/// resolving users associated with a payment token.
abstract class PaymentTokenRepository {
  /// Returns the payment token associated with the authenticated user.
  Future<Either<Failure, PaymentTokenEntity>> getMyPaymentToken();

  /// Returns the receiver associated with the provided payment token.
  Future<Either<Failure, PublicUserEntity>> findReceiverByToken(String token);
}
