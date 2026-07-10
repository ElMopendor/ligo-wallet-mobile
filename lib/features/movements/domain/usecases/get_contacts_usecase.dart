import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/contacts_repository.dart';

/// Returns the contacts available on the user's device.
class GetContactsUseCase implements UseCase<List<ContactEntity>, NoParams> {
  const GetContactsUseCase(this.repository);

  final ContactsRepository repository;

  @override
  Future<Either<Failure, List<ContactEntity>>> call(NoParams params) {
    return repository.getContacts();
  }
}
