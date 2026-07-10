import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';

abstract class UsersRepository {
  Future<Either<Failure, PublicUserEntity>> findByPhone(String phoneNumber);
  Future<Either<Failure, PublicUserEntity>> findCounterpartyByMovementId(
    String movementId,
  );
}
