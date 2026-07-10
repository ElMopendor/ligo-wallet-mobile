import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';

abstract class AccountsRepository {
  Future<Either<Failure, AccountEntity>> getMyAccount();
}
