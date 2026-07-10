import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';

/// Defines the contract for contact-related operations.
///
/// Implementations are responsible for retrieving contacts from the
/// underlying datasource.
abstract class ContactsRepository {
  /// Returns the contacts available on the user's device.
  Future<Either<Failure, List<ContactEntity>>> getContacts();
}
