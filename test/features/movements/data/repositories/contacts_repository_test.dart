import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/contacts_local_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/contacts_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/contacts_repository.dart';

class MockContactsLocalDataSource extends Mock implements ContactsLocalDataSource {}

void main() {
  late ContactsLocalDataSource localDataSource;
  late ContactsRepository repository;

  const contacts = [
    ContactEntity(name: 'Luis Rojas', phone: '999999999'),
    ContactEntity(name: 'Shina', phone: '988888888'),
  ];

  setUp(() {
    localDataSource = MockContactsLocalDataSource();
    repository = ContactsRepositoryImpl(localDataSource);
  });

  group('getContacts', () {
    test('debe devolver Right con los contactos cuando el datasource responde correctamente', () async {
      when(() => localDataSource.getContacts()).thenAnswer((_) async => contacts);

      final result = await repository.getContacts();

      expect(result, const Right<Failure, List<ContactEntity>>(contacts));

      verify(() => localDataSource.getContacts()).called(1);

      verifyNoMoreInteractions(localDataSource);
    });

    test('debe devolver failure de permiso cuando el permiso es denegado', () async {
      when(() => localDataSource.getContacts()).thenThrow(const ContactsPermissionException());

      final result = await repository.getContacts();

      expect(result, const Left<Failure, List<ContactEntity>>(Failure(message: 'Permiso de contactos denegado.')));

      verify(() => localDataSource.getContacts()).called(1);

      verifyNoMoreInteractions(localDataSource);
    });

    test('debe devolver failure genérico cuando ocurre otro error', () async {
      when(() => localDataSource.getContacts()).thenThrow(Exception('Error inesperado'));

      final result = await repository.getContacts();

      expect(
        result,
        const Left<Failure, List<ContactEntity>>(Failure(message: 'No se pudieron cargar los contactos.')),
      );

      verify(() => localDataSource.getContacts()).called(1);

      verifyNoMoreInteractions(localDataSource);
    });
  });
}
