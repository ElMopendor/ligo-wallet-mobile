import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/contacts_local_datasource.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/contacts_repository.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  const ContactsRepositoryImpl(this.localDataSource);

  final ContactsLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<ContactEntity>>> getContacts() async {
    try {
      final contacts = await localDataSource.getContacts();

      return Right(contacts);
    } on ContactsPermissionException {
      return const Left(Failure(message: 'Permiso de contactos denegado.'));
    } catch (_) {
      return const Left(
        Failure(message: 'No se pudieron cargar los contactos.'),
      );
    }
  }
}
