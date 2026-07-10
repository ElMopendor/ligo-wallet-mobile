import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_movement_detail_usecase.dart';

class MockMovementsRepository extends Mock implements MovementsRepository {}

class MockMovementEntity extends Mock implements MovementEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late MovementsRepository repository;
  late GetMovementDetailUseCase useCase;
  late MovementEntity movement;
  late Failure failure;

  const params = GetMovementDetailParams('movement-1');

  setUp(() {
    repository = MockMovementsRepository();
    useCase = GetMovementDetailUseCase(repository);
    movement = MockMovementEntity();
    failure = MockFailure();
  });

  test('debe retornar el detalle del movimiento', () async {
    when(
      () => repository.getMovementDetail('movement-1'),
    ).thenAnswer((_) async => Right<Failure, MovementEntity>(movement));

    final result = await useCase(params);

    expect(result, Right<Failure, MovementEntity>(movement));

    verify(() => repository.getMovementDetail('movement-1')).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(
      () => repository.getMovementDetail('movement-1'),
    ).thenAnswer((_) async => Left<Failure, MovementEntity>(failure));

    final result = await useCase(params);

    expect(result, Left<Failure, MovementEntity>(failure));

    verify(() => repository.getMovementDetail('movement-1')).called(1);

    verifyNoMoreInteractions(repository);
  });
}
