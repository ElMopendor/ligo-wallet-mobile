import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/features/movements/data/datasources/contacts_local_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/providers/contacts_provider.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';

class MockContactsProvider extends Mock implements ContactsProvider {}

void main() {
  late ContactsProvider contactsProvider;
  late ContactsLocalDataSource dataSource;

  setUp(() {
    contactsProvider = MockContactsProvider();
    dataSource = ContactsLocalDataSourceImpl(contactsProvider);
  });

  group('getContacts', () {
    test('debe solicitar permiso de lectura y lanzar ContactsPermissionException '
        'cuando no es concedido', () async {
      when(() => contactsProvider.requestReadPermission()).thenAnswer((_) async => PermissionStatus.denied);

      expect(dataSource.getContacts, throwsA(isA<ContactsPermissionException>()));

      verify(() => contactsProvider.requestReadPermission()).called(1);

      verifyNever(() => contactsProvider.getContacts());
    });

    test('debe obtener y mapear los contactos cuando el permiso es concedido', () async {
      final contacts = [
        Contact(
          displayName: 'Luis Rojas',
          phones: [
            Phone(number: ' 999999999 '),
            Phone(number: '988888888'),
          ],
        ),
        Contact(
          displayName: 'Shina',
          phones: [Phone(number: '977777777')],
        ),
      ];

      when(() => contactsProvider.requestReadPermission()).thenAnswer((_) async => PermissionStatus.granted);

      when(() => contactsProvider.getContacts()).thenAnswer((_) async => contacts);

      final result = await dataSource.getContacts();

      expect(result, const [
        ContactEntity(name: 'Luis Rojas', phone: '999999999'),
        ContactEntity(name: 'Luis Rojas', phone: '988888888'),
        ContactEntity(name: 'Shina', phone: '977777777'),
      ]);

      verify(() => contactsProvider.requestReadPermission()).called(1);

      verify(() => contactsProvider.getContacts()).called(1);

      verifyNoMoreInteractions(contactsProvider);
    });

    test('debe ignorar contactos sin nombre', () async {
      final contacts = [
        Contact(
          displayName: '   ',
          phones: [Phone(number: '999999999')],
        ),
      ];

      when(() => contactsProvider.requestReadPermission()).thenAnswer((_) async => PermissionStatus.granted);

      when(() => contactsProvider.getContacts()).thenAnswer((_) async => contacts);

      final result = await dataSource.getContacts();

      expect(result, isEmpty);
    });

    test('debe ignorar teléfonos vacíos', () async {
      final contacts = [
        Contact(
          displayName: 'Luis Rojas',
          phones: [
            Phone(number: '   '),
            Phone(number: '999999999'),
          ],
        ),
      ];

      when(() => contactsProvider.requestReadPermission()).thenAnswer((_) async => PermissionStatus.granted);

      when(() => contactsProvider.getContacts()).thenAnswer((_) async => contacts);

      final result = await dataSource.getContacts();

      expect(result, const [ContactEntity(name: 'Luis Rojas', phone: '999999999')]);
    });

    test('debe devolver una lista vacía cuando no existen contactos', () async {
      when(() => contactsProvider.requestReadPermission()).thenAnswer((_) async => PermissionStatus.granted);

      when(() => contactsProvider.getContacts()).thenAnswer((_) async => <Contact>[]);

      final result = await dataSource.getContacts();

      expect(result, isEmpty);
    });

    test('debe propagar errores ocurridos al consultar los contactos', () async {
      final exception = Exception('No se pudieron leer los contactos');

      when(() => contactsProvider.requestReadPermission()).thenAnswer((_) async => PermissionStatus.granted);

      when(() => contactsProvider.getContacts()).thenThrow(exception);

      expect(dataSource.getContacts, throwsA(same(exception)));
    });
  });
}
