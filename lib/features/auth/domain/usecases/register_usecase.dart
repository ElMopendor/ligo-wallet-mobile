import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';

/// Registers a new user.
class RegisterUseCase implements UseCase<Unit, RegisterParams> {
  const RegisterUseCase(this.repository);

  final AuthRepository repository;

  @override
  Future<Either<Failure, Unit>> call(RegisterParams params) {
    return repository.register(
      name: params.name,
      email: params.email,
      phoneNumber: params.phoneNumber,
      password: params.password,
    );
  }
}

class RegisterParams extends Equatable {
  const RegisterParams({required this.name, required this.email, required this.phoneNumber, required this.password});

  final String name;
  final String email;
  final String phoneNumber;
  final String password;

  @override
  List<Object?> get props => [name, email, phoneNumber, password];
}
