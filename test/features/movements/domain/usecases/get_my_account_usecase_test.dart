import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/accounts_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_my_account_usecase.dart';

class MockAccountsRepository extends Mock implements AccountsRepository {}

class MockAccountEntity extends Mock implements AccountEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late AccountsRepository repository;
  late GetMyAccountUseCase useCase;
  late AccountEntity account;
  late Failure failure;

  setUp(() {
    repository = MockAccountsRepository();
    useCase = GetMyAccountUseCase(repository);
    account = MockAccountEntity();
    failure = MockFailure();
  });

  test('debe retornar la cuenta del usuario', () async {
    when(() => repository.getMyAccount()).thenAnswer((_) async => Right<Failure, AccountEntity>(account));

    final result = await useCase(const NoParams());

    expect(result, Right<Failure, AccountEntity>(account));

    verify(() => repository.getMyAccount()).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(() => repository.getMyAccount()).thenAnswer((_) async => Left<Failure, AccountEntity>(failure));

    final result = await useCase(const NoParams());

    expect(result, Left<Failure, AccountEntity>(failure));

    verify(() => repository.getMyAccount()).called(1);

    verifyNoMoreInteractions(repository);
  });
}
