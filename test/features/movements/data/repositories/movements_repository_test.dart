import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/movements_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movement_model.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movements_page_model.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/movements_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movements_page_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';

class MockMovementsRemoteDataSource extends Mock implements MovementsRemoteDataSource {}

class MockMovementModel extends Mock implements MovementModel {}

class MockMovementsPageModel extends Mock implements MovementsPageModel {}

void main() {
  late MovementsRemoteDataSource remoteDataSource;
  late MovementsRepository repository;
  late MovementModel movement;
  late MovementsPageModel movementsPage;

  setUp(() {
    remoteDataSource = MockMovementsRemoteDataSource();
    repository = MovementsRepositoryImpl(remoteDataSource);
    movement = MockMovementModel();
    movementsPage = MockMovementsPageModel();
  });

  group('getMovements', () {
    test('debe devolver Right con la página de movimientos', () async {
      when(
        () => remoteDataSource.getMovements(search: 'Luis', type: 'INCOME', status: 'COMPLETED', page: 2, limit: 10),
      ).thenAnswer((_) async => movementsPage);

      final result = await repository.getMovements(
        search: 'Luis',
        type: 'INCOME',
        status: 'COMPLETED',
        page: 2,
        limit: 10,
      );

      expect(result, Right<Failure, MovementsPageEntity>(movementsPage));

      verify(
        () => remoteDataSource.getMovements(search: 'Luis', type: 'INCOME', status: 'COMPLETED', page: 2, limit: 10),
      ).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left cuando el datasource falla', () async {
      when(
        () => remoteDataSource.getMovements(search: null, type: null, status: null, page: 1, limit: 20),
      ).thenThrow(Exception('Error loading movements'));

      final result = await repository.getMovements();

      expect(result.isLeft(), isTrue);

      verify(() => remoteDataSource.getMovements(search: null, type: null, status: null, page: 1, limit: 20)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });
  });

  group('getMovementDetail', () {
    test('debe devolver Right con el movimiento', () async {
      when(() => remoteDataSource.getMovementDetail('movement-1')).thenAnswer((_) async => movement);

      final result = await repository.getMovementDetail('movement-1');

      expect(result, Right<Failure, MovementEntity>(movement));

      verify(() => remoteDataSource.getMovementDetail('movement-1')).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left cuando el datasource falla', () async {
      when(() => remoteDataSource.getMovementDetail('movement-1')).thenThrow(Exception('Error loading detail'));

      final result = await repository.getMovementDetail('movement-1');

      expect(result.isLeft(), isTrue);

      verify(() => remoteDataSource.getMovementDetail('movement-1')).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });
  });

  group('transferMoney', () {
    test('debe devolver Right con el movimiento creado', () async {
      when(
        () => remoteDataSource.transferMoney(receiverUserId: 'receiver-1', amount: 150.50),
      ).thenAnswer((_) async => movement);

      final result = await repository.transferMoney(receiverUserId: 'receiver-1', amount: 150.50);

      expect(result, Right<Failure, MovementEntity>(movement));

      verify(() => remoteDataSource.transferMoney(receiverUserId: 'receiver-1', amount: 150.50)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left cuando el datasource falla', () async {
      when(
        () => remoteDataSource.transferMoney(receiverUserId: 'receiver-1', amount: 150.50),
      ).thenThrow(Exception('Transfer failed'));

      final result = await repository.transferMoney(receiverUserId: 'receiver-1', amount: 150.50);

      expect(result.isLeft(), isTrue);

      verify(() => remoteDataSource.transferMoney(receiverUserId: 'receiver-1', amount: 150.50)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });
  });
}
