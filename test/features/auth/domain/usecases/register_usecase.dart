import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/register_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockFailure extends Mock implements Failure {}

void main() {
  late AuthRepository repository;
  late RegisterUseCase useCase;

  const params = RegisterParams(
    name: 'Luis Rojas',
    email: 'luis@ligo.com',
    phoneNumber: '999999999',
    password: 'Password123',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = RegisterUseCase(repository);
  });

  test('debe delegar el registro al repositorio y devolver Right(unit)', () async {
    const expected = Right<Failure, Unit>(unit);

    when(
      () => repository.register(
        name: params.name,
        email: params.email,
        phoneNumber: params.phoneNumber,
        password: params.password,
      ),
    ).thenAnswer((_) async => expected);

    final result = await useCase(params);

    expect(result, expected);

    verify(
      () => repository.register(
        name: params.name,
        email: params.email,
        phoneNumber: params.phoneNumber,
        password: params.password,
      ),
    ).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe devolver el failure obtenido desde el repositorio', () async {
    final failure = MockFailure();
    final expected = Left<Failure, Unit>(failure);

    when(
      () => repository.register(
        name: params.name,
        email: params.email,
        phoneNumber: params.phoneNumber,
        password: params.password,
      ),
    ).thenAnswer((_) async => expected);

    final result = await useCase(params);

    expect(result, expected);

    verify(
      () => repository.register(
        name: params.name,
        email: params.email,
        phoneNumber: params.phoneNumber,
        password: params.password,
      ),
    ).called(1);

    verifyNoMoreInteractions(repository);
  });
}
