import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/network/error_handler.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/accounts_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/accounts_repository.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  const AccountsRepositoryImpl(this.remoteDataSource);

  final AccountsRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, AccountEntity>> getMyAccount() async {
    try {
      final account = await remoteDataSource.getMyAccount();
      return Right(account);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }
}
