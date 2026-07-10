import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/network/error_handler.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/users_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/users_repository.dart';

class UsersRepositoryImpl implements UsersRepository {
  const UsersRepositoryImpl(this.remoteDataSource);

  final UsersRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, PublicUserEntity>> findByPhone(
    String phoneNumber,
  ) async {
    try {
      final user = await remoteDataSource.findByPhone(phoneNumber);
      return Right(user);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, PublicUserEntity>> findCounterpartyByMovementId(
    String movementId,
  ) async {
    try {
      final user = await remoteDataSource.findCounterpartyByMovementId(
        movementId,
      );

      return Right(user);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }
}
