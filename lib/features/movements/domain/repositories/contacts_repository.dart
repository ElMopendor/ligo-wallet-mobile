import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';

abstract class ContactsRepository {
  Future<Either<Failure, List<ContactEntity>>> getContacts();
}
