import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/get_current_user_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserEntity extends Mock implements UserEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late AuthRepository repository;
  late GetCurrentUserUseCase useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = GetCurrentUserUseCase(repository);
  });

  test('debe devolver el usuario obtenido desde el repositorio', () async {
    final user = MockUserEntity();
    final expected = Right<Failure, UserEntity>(user);

    when(() => repository.getCurrentUser()).thenAnswer((_) async => expected);

    final result = await useCase(const NoParams());

    expect(result, expected);

    verify(() => repository.getCurrentUser()).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe devolver el failure obtenido desde el repositorio', () async {
    final failure = MockFailure();
    final expected = Left<Failure, UserEntity>(failure);

    when(() => repository.getCurrentUser()).thenAnswer((_) async => expected);

    final result = await useCase(const NoParams());

    expect(result, expected);

    verify(() => repository.getCurrentUser()).called(1);

    verifyNoMoreInteractions(repository);
  });
}
