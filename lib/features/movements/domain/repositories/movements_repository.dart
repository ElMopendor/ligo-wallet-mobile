import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movements_page_entity.dart';

abstract class MovementsRepository {
  Future<Either<Failure, MovementsPageEntity>> getMovements({
    String? search,
    String? type,
    String? status,
    int page,
    int? limit,
  });

  Future<Either<Failure, MovementEntity>> getMovementDetail(String id);

  Future<Either<Failure, MovementEntity>> transferMoney({
    required String receiverUserId,
    required double amount,
  });
}
