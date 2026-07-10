import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/payment_token_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/payment_token_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_my_payment_token_usecase.dart';

class MockPaymentTokenRepository extends Mock implements PaymentTokenRepository {}

class MockPaymentTokenEntity extends Mock implements PaymentTokenEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late PaymentTokenRepository repository;
  late GetMyPaymentTokenUseCase useCase;
  late PaymentTokenEntity paymentToken;
  late Failure failure;

  setUp(() {
    repository = MockPaymentTokenRepository();
    useCase = GetMyPaymentTokenUseCase(repository);
    paymentToken = MockPaymentTokenEntity();
    failure = MockFailure();
  });

  test('debe retornar el payment token del usuario', () async {
    when(
      () => repository.getMyPaymentToken(),
    ).thenAnswer((_) async => Right<Failure, PaymentTokenEntity>(paymentToken));

    final result = await useCase(const NoParams());

    expect(result, Right<Failure, PaymentTokenEntity>(paymentToken));

    verify(() => repository.getMyPaymentToken()).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(() => repository.getMyPaymentToken()).thenAnswer((_) async => Left<Failure, PaymentTokenEntity>(failure));

    final result = await useCase(const NoParams());

    expect(result, Left<Failure, PaymentTokenEntity>(failure));

    verify(() => repository.getMyPaymentToken()).called(1);

    verifyNoMoreInteractions(repository);
  });
}
