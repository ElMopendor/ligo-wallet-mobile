import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/payment_token_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_receiver_by_payment_token_usecase.dart';

class MockPaymentTokenRepository extends Mock implements PaymentTokenRepository {}

class MockPublicUserEntity extends Mock implements PublicUserEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late PaymentTokenRepository repository;
  late FindReceiverByPaymentTokenUseCase useCase;
  late PublicUserEntity user;
  late Failure failure;

  const params = FindReceiverByPaymentTokenParams('payment-token');

  setUp(() {
    repository = MockPaymentTokenRepository();
    useCase = FindReceiverByPaymentTokenUseCase(repository);
    user = MockPublicUserEntity();
    failure = MockFailure();
  });

  test('debe retornar el receptor encontrado por payment token', () async {
    when(
      () => repository.findReceiverByToken('payment-token'),
    ).thenAnswer((_) async => Right<Failure, PublicUserEntity>(user));

    final result = await useCase(params);

    expect(result, Right<Failure, PublicUserEntity>(user));

    verify(() => repository.findReceiverByToken('payment-token')).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(
      () => repository.findReceiverByToken('payment-token'),
    ).thenAnswer((_) async => Left<Failure, PublicUserEntity>(failure));

    final result = await useCase(params);

    expect(result, Left<Failure, PublicUserEntity>(failure));

    verify(() => repository.findReceiverByToken('payment-token')).called(1);

    verifyNoMoreInteractions(repository);
  });
}
