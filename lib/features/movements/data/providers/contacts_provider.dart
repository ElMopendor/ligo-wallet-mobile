import 'package:flutter_contacts/flutter_contacts.dart';

abstract class ContactsProvider {
  Future<PermissionStatus> requestReadPermission();

  Future<List<Contact>> getContacts();
}

class FlutterContactsProvider implements ContactsProvider {
  const FlutterContactsProvider();

  @override
  Future<PermissionStatus> requestReadPermission() {
    return FlutterContacts.permissions.request(PermissionType.read);
  }

  @override
  Future<List<Contact>> getContacts() {
    return FlutterContacts.getAll(properties: {ContactProperty.name, ContactProperty.phone});
  }
}
