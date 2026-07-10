import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/accounts_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/models/account_model.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/accounts_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/accounts_repository.dart';

class MockAccountsRemoteDataSource extends Mock implements AccountsRemoteDataSource {}

class MockAccountModel extends Mock implements AccountModel {}

void main() {
  late AccountsRemoteDataSource remoteDataSource;
  late AccountsRepository repository;
  late AccountModel account;

  setUp(() {
    remoteDataSource = MockAccountsRemoteDataSource();
    repository = AccountsRepositoryImpl(remoteDataSource);
    account = MockAccountModel();
  });

  group('getMyAccount', () {
    test('debe devolver Right con la cuenta cuando el datasource responde correctamente', () async {
      when(() => remoteDataSource.getMyAccount()).thenAnswer((_) async => account);

      final result = await repository.getMyAccount();

      expect(result, Right<Failure, AccountEntity>(account));

      verify(() => remoteDataSource.getMyAccount()).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left cuando el datasource lanza una excepción', () async {
      when(() => remoteDataSource.getMyAccount()).thenThrow(Exception('No se pudo cargar la cuenta'));

      final result = await repository.getMyAccount();

      expect(result.isLeft(), isTrue);

      verify(() => remoteDataSource.getMyAccount()).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });
  });
}
