import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/users_repository.dart';

/// Returns the public information of a user by phone number.
class FindUserByPhoneUseCase implements UseCase<PublicUserEntity, FindUserByPhoneParams> {
  const FindUserByPhoneUseCase(this.repository);

  final UsersRepository repository;

  @override
  Future<Either<Failure, PublicUserEntity>> call(FindUserByPhoneParams params) {
    return repository.findByPhone(params.phoneNumber);
  }
}

class FindUserByPhoneParams extends Equatable {
  const FindUserByPhoneParams(this.phoneNumber);

  final String phoneNumber;

  @override
  List<Object?> get props => [phoneNumber];
}
