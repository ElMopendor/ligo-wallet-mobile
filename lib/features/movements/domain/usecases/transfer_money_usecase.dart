import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';

/// Transfers money to another user.
class TransferMoneyUseCase implements UseCase<MovementEntity, TransferMoneyParams> {
  const TransferMoneyUseCase(this.repository);

  final MovementsRepository repository;

  @override
  Future<Either<Failure, MovementEntity>> call(TransferMoneyParams params) {
    return repository.transferMoney(receiverUserId: params.receiverUserId, amount: params.amount);
  }
}

class TransferMoneyParams extends Equatable {
  const TransferMoneyParams({required this.receiverUserId, required this.amount});

  final String receiverUserId;
  final double amount;

  @override
  List<Object?> get props => [receiverUserId, amount];
}
