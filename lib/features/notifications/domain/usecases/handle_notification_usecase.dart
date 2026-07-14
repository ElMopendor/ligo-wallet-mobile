import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/entities/notification_entity.dart';
import 'package:ligo_wallet_app/features/notifications/domain/repositories/notifications_repository.dart';

/// Exposes incoming and opened push notifications.
class HandleNotificationUseCase implements UseCase<NotificationEntity?, NoParams> {
  const HandleNotificationUseCase(this.repository);

  final NotificationsRepository repository;

  /// Notifications received while the application is open.
  Stream<NotificationEntity> get onNotificationReceived {
    return repository.onNotificationReceived;
  }

  /// Notifications opened from the system notification tray.
  Stream<NotificationEntity> get onNotificationOpened {
    return repository.onNotificationOpened;
  }

  /// Firebase device token refresh events.
  Stream<String> get onTokenRefresh {
    return repository.onTokenRefresh;
  }

  /// Returns the notification that opened a terminated application.
  @override
  Future<Either<Failure, NotificationEntity?>> call(NoParams params) {
    return repository.getInitialNotification();
  }
}
