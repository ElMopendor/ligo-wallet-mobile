import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/error_handler.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.storageService,
  });

  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService storageService;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await remoteDataSource.login(
        identifier: identifier,
        password: password,
      );

      await storageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );

      return Right(response.user);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      await remoteDataSource.register(
        name: name,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
      );

      return const Right(unit);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final user = await remoteDataSource.me();
      return Right(user);
    } catch (error) {
      await storageService.clearTokens();
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final refreshToken = await storageService.getRefreshToken();

      if (refreshToken != null) {
        await remoteDataSource.logout(refreshToken: refreshToken);
      }

      await storageService.clearTokens();

      return const Right(null);
    } catch (error) {
      await storageService.clearTokens();
      return Left(ErrorHandler.handle(error));
    }
  }
}
