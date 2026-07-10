import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/network/error_handler.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/movements_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movements_page_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';

class MovementsRepositoryImpl implements MovementsRepository {
  MovementsRepositoryImpl(this.remoteDataSource);

  final MovementsRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, MovementsPageEntity>> getMovements({
    String? search,
    String? type,
    String? status,
    int page = 1,
    int? limit = 20,
  }) async {
    try {
      final result = await remoteDataSource.getMovements(
        search: search,
        type: type,
        status: status,
        page: page,
        limit: limit,
      );

      return Right(result);
    } catch (error, st) {
      print(error);
      print(st);
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, MovementEntity>> getMovementDetail(String id) async {
    try {
      final result = await remoteDataSource.getMovementDetail(id);

      return Right(result);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, MovementEntity>> transferMoney({
    required String receiverUserId,
    required double amount,
  }) async {
    try {
      final movement = await remoteDataSource.transferMoney(
        receiverUserId: receiverUserId,
        amount: amount,
      );

      return Right(movement);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }
}
