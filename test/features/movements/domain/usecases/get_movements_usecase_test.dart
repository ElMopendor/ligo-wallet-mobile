import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movements_page_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_movements_usecase.dart';

class MockMovementsRepository extends Mock implements MovementsRepository {}

class MockMovementsPageEntity extends Mock implements MovementsPageEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late MovementsRepository repository;
  late GetMovementsUseCase useCase;
  late MovementsPageEntity movementsPage;
  late Failure failure;

  const params = GetMovementsParams(search: 'Luis', type: 'INCOME', status: 'COMPLETED', page: 2, limit: 10);

  setUp(() {
    repository = MockMovementsRepository();
    useCase = GetMovementsUseCase(repository);
    movementsPage = MockMovementsPageEntity();
    failure = MockFailure();
  });

  test('debe retornar la página de movimientos', () async {
    when(
      () => repository.getMovements(search: 'Luis', type: 'INCOME', status: 'COMPLETED', page: 2, limit: 10),
    ).thenAnswer((_) async => Right<Failure, MovementsPageEntity>(movementsPage));

    final result = await useCase(params);

    expect(result, Right<Failure, MovementsPageEntity>(movementsPage));

    verify(
      () => repository.getMovements(search: 'Luis', type: 'INCOME', status: 'COMPLETED', page: 2, limit: 10),
    ).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(
      () => repository.getMovements(search: 'Luis', type: 'INCOME', status: 'COMPLETED', page: 2, limit: 10),
    ).thenAnswer((_) async => Left<Failure, MovementsPageEntity>(failure));

    final result = await useCase(params);

    expect(result, Left<Failure, MovementsPageEntity>(failure));

    verify(
      () => repository.getMovements(search: 'Luis', type: 'INCOME', status: 'COMPLETED', page: 2, limit: 10),
    ).called(1);

    verifyNoMoreInteractions(repository);
  });
}
