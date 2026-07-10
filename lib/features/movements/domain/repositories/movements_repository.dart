import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movements_page_entity.dart';

/// Defines the contract for movement-related operations.
///
/// Implementations are responsible for retrieving and managing movements
/// through the underlying datasource.
abstract class MovementsRepository {
  /// Returns a paginated list of movements.
  Future<Either<Failure, MovementsPageEntity>> getMovements({
    String? search,
    String? type,
    String? status,
    int page,
    int? limit,
  });

  /// Returns the details of a specific movement.
  Future<Either<Failure, MovementEntity>> getMovementDetail(String id);

  /// Transfers money to another user.
  Future<Either<Failure, MovementEntity>> transferMoney({required String receiverUserId, required double amount});
}
