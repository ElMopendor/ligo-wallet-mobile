import 'package:dartz/dartz.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/network/error_handler.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/payment_token_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/payment_token_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/payment_token_repository.dart';

class PaymentTokenRepositoryImpl implements PaymentTokenRepository {
  const PaymentTokenRepositoryImpl(this.remoteDataSource);

  final PaymentTokenRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, PaymentTokenEntity>> getMyPaymentToken() async {
    try {
      final result = await remoteDataSource.getMyPaymentToken();
      return Right(result);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, PublicUserEntity>> findReceiverByToken(
    String token,
  ) async {
    try {
      final receiver = await remoteDataSource.findReceiverByToken(token);
      return Right(receiver);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }
}
