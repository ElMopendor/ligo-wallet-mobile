import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/login_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserEntity extends Mock implements UserEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late AuthRepository repository;
  late LoginUseCase useCase;

  const params = LoginParams(identifier: 'demo@ligo.com', password: 'Password123');

  setUp(() {
    repository = MockAuthRepository();
    useCase = LoginUseCase(repository);
  });

  test('debe delegar el login al repositorio y devolver el usuario', () async {
    final user = MockUserEntity();
    final expected = Right<Failure, UserEntity>(user);

    when(
      () => repository.login(identifier: params.identifier, password: params.password),
    ).thenAnswer((_) async => expected);

    final result = await useCase(params);

    expect(result, expected);

    verify(() => repository.login(identifier: params.identifier, password: params.password)).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe devolver el failure obtenido desde el repositorio', () async {
    final failure = MockFailure();
    final expected = Left<Failure, UserEntity>(failure);

    when(
      () => repository.login(identifier: params.identifier, password: params.password),
    ).thenAnswer((_) async => expected);

    final result = await useCase(params);

    expect(result, expected);

    verify(() => repository.login(identifier: params.identifier, password: params.password)).called(1);

    verifyNoMoreInteractions(repository);
  });
}
