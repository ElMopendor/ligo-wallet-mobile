import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/users_repository.dart';

/// Returns the counterparty associated with a movement.
class FindCounterpartyByMovementUseCase implements UseCase<PublicUserEntity, FindCounterpartyByMovementParams> {
  const FindCounterpartyByMovementUseCase(this.repository);

  final UsersRepository repository;

  @override
  Future<Either<Failure, PublicUserEntity>> call(FindCounterpartyByMovementParams params) {
    return repository.findCounterpartyByMovementId(params.movementId);
  }
}

class FindCounterpartyByMovementParams extends Equatable {
  const FindCounterpartyByMovementParams(this.movementId);

  final String movementId;

  @override
  List<Object?> get props => [movementId];
}
