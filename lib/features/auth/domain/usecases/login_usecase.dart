import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';

/// Authenticates a user.
class LoginUseCase implements UseCase<UserEntity, LoginParams> {
  const LoginUseCase(this.repository);

  final AuthRepository repository;

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) {
    return repository.login(identifier: params.identifier, password: params.password);
  }
}

class LoginParams extends Equatable {
  const LoginParams({required this.identifier, required this.password});

  final String identifier;
  final String password;

  @override
  List<Object?> get props => [identifier, password];
}
