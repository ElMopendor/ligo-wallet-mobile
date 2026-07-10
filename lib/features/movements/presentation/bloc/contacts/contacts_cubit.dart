import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_contacts_usecase.dart';

part 'contacts_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit({required this.getContactsUseCase})
    : super(const ContactsInitial());

  final GetContactsUseCase getContactsUseCase;

  List<ContactEntity> _contacts = [];

  Future<void> loadContacts() async {
    emit(const ContactsLoading());

    final result = await getContactsUseCase(const NoParams());

    result.fold((failure) => emit(ContactsFailure(failure.message)), (
      contacts,
    ) {
      _contacts = contacts;
      emit(ContactsSuccess(contacts: contacts));
    });
  }

  void search(String value) {
    final query = value.trim();
    final normalizedNameQuery = query.toLowerCase();
    final normalizedPhoneQuery = query.replaceAll(RegExp(r'\D'), '');

    if (query.isEmpty) {
      emit(ContactsSuccess(contacts: _contacts, search: query));
      return;
    }

    final filtered = _contacts.where((contact) {
      final normalizedName = contact.name.trim().toLowerCase();
      final normalizedPhone = contact.phone.replaceAll(RegExp(r'\D'), '');

      final matchesName = normalizedName.contains(normalizedNameQuery);
      final matchesPhone =
          normalizedPhoneQuery.isNotEmpty &&
          normalizedPhone.contains(normalizedPhoneQuery);
      return matchesName || matchesPhone;
    }).toList();

    emit(ContactsSuccess(contacts: filtered, search: query));
  }
}
