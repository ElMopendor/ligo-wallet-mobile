import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/contacts_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_contacts_usecase.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

class MockFailure extends Mock implements Failure {}

void main() {
  late ContactsRepository repository;
  late GetContactsUseCase useCase;
  late Failure failure;

  const contacts = [
    ContactEntity(name: 'Luis Rojas', phone: '999999999'),
    ContactEntity(name: 'Shina', phone: '988888888'),
  ];

  setUp(() {
    repository = MockContactsRepository();
    useCase = GetContactsUseCase(repository);
    failure = MockFailure();
  });

  test('debe retornar la lista de contactos', () async {
    when(() => repository.getContacts()).thenAnswer((_) async => const Right<Failure, List<ContactEntity>>(contacts));

    final result = await useCase(const NoParams());

    expect(result, const Right<Failure, List<ContactEntity>>(contacts));

    verify(() => repository.getContacts()).called(1);

    verifyNoMoreInteractions(repository);
  });

  test('debe retornar Failure cuando el repositorio falla', () async {
    when(() => repository.getContacts()).thenAnswer((_) async => Left<Failure, List<ContactEntity>>(failure));

    final result = await useCase(const NoParams());

    expect(result, Left<Failure, List<ContactEntity>>(failure));

    verify(() => repository.getContacts()).called(1);

    verifyNoMoreInteractions(repository);
  });
}
