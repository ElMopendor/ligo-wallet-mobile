import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/network/error_handler.dart';
import 'package:ligo_wallet_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:ligo_wallet_app/features/notifications/domain/entities/notification_entity.dart';
import 'package:ligo_wallet_app/features/notifications/domain/repositories/notifications_repository.dart';

/// Default implementation of [NotificationsRepository].
///
/// Coordinates Firebase Cloud Messaging and the backend device registration
/// endpoint while exposing domain notification entities.
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this.remoteDataSource);

  final NotificationsRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, Unit>> initialize() async {
    try {
      await remoteDataSource.initialize();

      return const Right(unit);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, String?>> getDeviceToken() async {
    try {
      final token = await remoteDataSource.getDeviceToken();

      return Right(token);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> registerDeviceToken({required String token, required String platform}) async {
    try {
      await remoteDataSource.registerDeviceToken(token: token, platform: platform);

      return const Right(unit);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }

  @override
  Stream<String> get onTokenRefresh {
    return remoteDataSource.onTokenRefresh;
  }

  @override
  Stream<NotificationEntity> get onNotificationReceived {
    return remoteDataSource.onNotificationReceived;
  }

  @override
  Stream<NotificationEntity> get onNotificationOpened {
    return remoteDataSource.onNotificationOpened;
  }

  @override
  Future<Either<Failure, NotificationEntity?>> getInitialNotification() async {
    try {
      final notification = await remoteDataSource.getInitialNotification();

      return Right(notification);
    } catch (error) {
      return Left(ErrorHandler.handle(error));
    }
  }
}
