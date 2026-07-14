import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/notifications/domain/entities/notification_entity.dart';

/// Defines the contract for push notification operations.
abstract class NotificationsRepository {
  /// Initializes push notification permissions and platform configuration.
  Future<Either<Failure, Unit>> initialize();

  /// Returns the current Firebase Cloud Messaging device token.
  Future<Either<Failure, String?>> getDeviceToken();

  /// Registers the device token in the backend.
  Future<Either<Failure, Unit>> registerDeviceToken({required String token, required String platform});

  /// Emits refreshed Firebase Cloud Messaging tokens.
  Stream<String> get onTokenRefresh;

  /// Emits notifications received while the application is in foreground.
  Stream<NotificationEntity> get onNotificationReceived;

  /// Emits notifications opened while the application was in background.
  Stream<NotificationEntity> get onNotificationOpened;

  /// Returns the notification responsible for opening a terminated app.
  Future<Either<Failure, NotificationEntity?>> getInitialNotification();
}
