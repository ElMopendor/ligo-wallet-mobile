import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';

/// Defines the contract for account-related operations.
///
/// Implementations are responsible for retrieving account information from
/// the underlying datasource.
abstract class AccountsRepository {
  /// Returns the account associated with the authenticated user.
  Future<Either<Failure, AccountEntity>> getMyAccount();
}
