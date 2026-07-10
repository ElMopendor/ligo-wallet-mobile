import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/transfer_money_usecase.dart';

class MockMovementsRepository extends Mock implements MovementsRepository {}

class MockMovementEntity extends Mock implements MovementEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late MovementsRepository repository;
  late TransferMoneyUseCase useCase;
  late MovementEntity movement;
  late Failure failure;

  const params = TransferMoneyParams(receiverUserId: 'receiver-1', amount: 150.50);

  setUp(() {
    repository = MockMovementsRepository();
    useCase = TransferMoneyUseCase(repository);
    movement = MockMovementEntity();
    failure = MockFailure();
  });

  test('debe retornar el movimiento generado por la transferencia', () async {
    when(
      () => repository.transferMoney(receiverUserId: 'receiver-1', amount: 150.50),
    ).thenAnswer((_) async => Right<Failure, MovementEntity>(movement));

    final result = await useCase(params);

    expect(result, Right<Failure, MovementEntity>(movement));

    verify(() => repository.transferMoney(receiverUserId: 'receiver-1', amount: 150.50)).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(
      () => repository.transferMoney(receiverUserId: 'receiver-1', amount: 150.50),
    ).thenAnswer((_) async => Left<Failure, MovementEntity>(failure));

    final result = await useCase(params);

    expect(result, Left<Failure, MovementEntity>(failure));

    verify(() => repository.transferMoney(receiverUserId: 'receiver-1', amount: 150.50)).called(1);

    verifyNoMoreInteractions(repository);
  });
}
