import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/auth/domain/entities/user_entity.dart';

/// Defines the contract for authentication operations.
///
/// Implementations are responsible for interacting with the underlying
/// authentication datasource while exposing domain entities.
abstract class AuthRepository {
  /// Authenticates a user using an email address or phone number.
  Future<Either<Failure, UserEntity>> login({
    required String identifier,
    required String password,
  });

  /// Registers a new user.
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  });

  /// Returns the currently authenticated user.
  Future<Either<Failure, UserEntity>> getCurrentUser();

  /// Ends the current authenticated session.
  Future<Either<Failure, void>> logout();
}
