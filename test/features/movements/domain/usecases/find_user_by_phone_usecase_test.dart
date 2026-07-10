import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/users_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_user_by_phone_usecase.dart';

class MockUsersRepository extends Mock implements UsersRepository {}

class MockPublicUserEntity extends Mock implements PublicUserEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late UsersRepository repository;
  late FindUserByPhoneUseCase useCase;
  late PublicUserEntity user;
  late Failure failure;

  const params = FindUserByPhoneParams('999999999');

  setUp(() {
    repository = MockUsersRepository();
    useCase = FindUserByPhoneUseCase(repository);
    user = MockPublicUserEntity();
    failure = MockFailure();
  });

  test('debe retornar el usuario encontrado por número de teléfono', () async {
    when(() => repository.findByPhone('999999999')).thenAnswer((_) async => Right<Failure, PublicUserEntity>(user));

    final result = await useCase(params);

    expect(result, Right<Failure, PublicUserEntity>(user));

    verify(() => repository.findByPhone('999999999')).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(() => repository.findByPhone('999999999')).thenAnswer((_) async => Left<Failure, PublicUserEntity>(failure));

    final result = await useCase(params);

    expect(result, Left<Failure, PublicUserEntity>(failure));

    verify(() => repository.findByPhone('999999999')).called(1);

    verifyNoMoreInteractions(repository);
  });
}
