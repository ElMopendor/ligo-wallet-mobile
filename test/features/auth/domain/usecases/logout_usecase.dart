import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/logout_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockFailure extends Mock implements Failure {}

void main() {
  late AuthRepository repository;
  late LogoutUseCase useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = LogoutUseCase(repository);
  });

  test('debe delegar el logout al repositorio y devolver Right', () async {
    const expected = Right<Failure, void>(null);

    when(() => repository.logout()).thenAnswer((_) async => expected);

    final result = await useCase(const NoParams());

    expect(result, expected);

    verify(() => repository.logout()).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe devolver el failure obtenido desde el repositorio', () async {
    final failure = MockFailure();
    final expected = Left<Failure, void>(failure);

    when(() => repository.logout()).thenAnswer((_) async => expected);

    final result = await useCase(const NoParams());

    expect(result, expected);

    verify(() => repository.logout()).called(1);

    verifyNoMoreInteractions(repository);
  });
}
