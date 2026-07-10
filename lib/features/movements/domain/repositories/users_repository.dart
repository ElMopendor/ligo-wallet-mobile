import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';

/// Defines the contract for user-related operations.
///
/// Implementations are responsible for retrieving public user information
/// from the underlying datasource.
abstract class UsersRepository {
  /// Finds a public user by phone number.
  Future<Either<Failure, PublicUserEntity>> findByPhone(String phoneNumber);

  /// Returns the counterparty associated with a movement.
  Future<Either<Failure, PublicUserEntity>> findCounterpartyByMovementId(String movementId);
}
