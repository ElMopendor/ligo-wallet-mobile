import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/payment_token_repository.dart';

/// Returns the public information of a user by token.
class FindReceiverByPaymentTokenUseCase implements UseCase<PublicUserEntity, FindReceiverByPaymentTokenParams> {
  const FindReceiverByPaymentTokenUseCase(this.repository);

  final PaymentTokenRepository repository;

  @override
  Future<Either<Failure, PublicUserEntity>> call(FindReceiverByPaymentTokenParams params) {
    return repository.findReceiverByToken(params.token);
  }
}

class FindReceiverByPaymentTokenParams extends Equatable {
  const FindReceiverByPaymentTokenParams(this.token);

  final String token;

  @override
  List<Object?> get props => [token];
}
