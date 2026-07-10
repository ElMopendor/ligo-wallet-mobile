import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';

/// Returns the details of a movement.
class GetMovementDetailUseCase implements UseCase<MovementEntity, GetMovementDetailParams> {
  const GetMovementDetailUseCase(this.repository);

  final MovementsRepository repository;

  @override
  Future<Either<Failure, MovementEntity>> call(GetMovementDetailParams params) {
    return repository.getMovementDetail(params.id);
  }
}

class GetMovementDetailParams extends Equatable {
  const GetMovementDetailParams(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
