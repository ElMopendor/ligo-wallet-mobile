part of 'contacts_cubit.dart';

sealed class ContactsState extends Equatable {
  const ContactsState();

  @override
  List<Object?> get props => [];
}

class ContactsInitial extends ContactsState {
  const ContactsInitial();
}

class ContactsLoading extends ContactsState {
  const ContactsLoading();
}

class ContactsSuccess extends ContactsState {
  const ContactsSuccess({required this.contacts, this.search = ''});

  final List<ContactEntity> contacts;
  final String search;

  String get normalizedSearchPhone => search.replaceAll(RegExp(r'\D'), '');

  bool get canTransferByPhone {
    return RegExp(r'^9\d{8}$').hasMatch(normalizedSearchPhone);
  }

  bool get showTransferByPhone {
    return canTransferByPhone && contacts.isEmpty;
  }

  @override
  List<Object?> get props => [contacts, search];
}

class ContactsFailure extends ContactsState {
  const ContactsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
