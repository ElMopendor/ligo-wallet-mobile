import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/account_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/accounts_repository.dart';

/// Returns the authenticated user's account.
class GetMyAccountUseCase implements UseCase<AccountEntity, NoParams> {
  const GetMyAccountUseCase(this.repository);

  final AccountsRepository repository;

  @override
  Future<Either<Failure, AccountEntity>> call(NoParams params) {
    return repository.getMyAccount();
  }
}
