import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:ligo_wallet_app/features/movements/data/providers/contacts_provider.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';

/// Defines the contract for local contact-related operations.
///
/// Implementations are responsible for accessing the device contacts.
abstract class ContactsLocalDataSource {
  /// Returns the contacts available on the user's device.
  Future<List<ContactEntity>> getContacts();
}

class ContactsLocalDataSourceImpl implements ContactsLocalDataSource {
  const ContactsLocalDataSourceImpl(this._contactsProvider);

  final ContactsProvider _contactsProvider;

  @override
  Future<List<ContactEntity>> getContacts() async {
    final permissionStatus = await _contactsProvider.requestReadPermission();

    if (permissionStatus != PermissionStatus.granted) {
      throw const ContactsPermissionException();
    }

    final contacts = await _contactsProvider.getContacts();

    return contacts
        .expand((contact) {
          final name = contact.displayName?.trim() ?? '';

          if (name.isEmpty) {
            return <ContactEntity>[];
          }

          return contact.phones.map((phone) => ContactEntity(name: name, phone: phone.number.trim()));
        })
        .where((contact) => contact.phone.isNotEmpty)
        .toList();
  }
}

class ContactsPermissionException implements Exception {
  const ContactsPermissionException();
}
