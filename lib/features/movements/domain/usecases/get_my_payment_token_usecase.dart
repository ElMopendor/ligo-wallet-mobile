import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/payment_token_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/payment_token_repository.dart';

/// Returns the authenticated user's payment token.
class GetMyPaymentTokenUseCase implements UseCase<PaymentTokenEntity, NoParams> {
  const GetMyPaymentTokenUseCase(this.repository);

  final PaymentTokenRepository repository;

  @override
  Future<Either<Failure, PaymentTokenEntity>> call(NoParams params) {
    return repository.getMyPaymentToken();
  }
}
