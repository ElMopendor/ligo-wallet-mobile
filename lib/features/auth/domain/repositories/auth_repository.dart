import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/features/auth/domain/entities/user_entity.dart';

import '../../../../core/error/failure.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String identifier,
    required String password,
  });
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  });
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<Either<Failure, void>> logout();
}
