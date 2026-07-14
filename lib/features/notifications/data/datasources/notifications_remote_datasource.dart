import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:ligo_wallet_app/features/notifications/data/models/notification_model.dart';

/// Defines the contract for remote push notification operations.
///
/// Implementations are responsible for communicating with Firebase Cloud
/// Messaging and registering device tokens through the REST API.
abstract class NotificationsRemoteDataSource {
  Future<void> initialize();

  Future<String?> getDeviceToken();

  Future<void> registerDeviceToken({required String token, required String platform});

  Stream<String> get onTokenRefresh;

  Stream<NotificationModel> get onNotificationReceived;

  Stream<NotificationModel> get onNotificationOpened;

  Future<NotificationModel?> getInitialNotification();
}

/// Firebase implementation of [NotificationsRemoteDataSource].
class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  const NotificationsRemoteDataSourceImpl({required FirebaseMessaging firebaseMessaging, required Dio dio})
    : _firebaseMessaging = firebaseMessaging,
      _dio = dio;

  final FirebaseMessaging _firebaseMessaging;
  final Dio _dio;

  @override
  Future<void> initialize() async {
    await _firebaseMessaging.requestPermission(alert: true, badge: true, sound: true);
    await _firebaseMessaging.setForegroundNotificationPresentationOptions(alert: false, badge: true, sound: true);
  }

  @override
  Future<String?> getDeviceToken() {
    final token = _firebaseMessaging.getToken();
    return token;
  }

  @override
  Future<void> registerDeviceToken({required String token, required String platform}) async {
    await _dio.post<void>('/notification-devices', data: {'token': token, 'platform': platform});
  }

  @override
  Stream<String> get onTokenRefresh {
    return _firebaseMessaging.onTokenRefresh;
  }

  @override
  Stream<NotificationModel> get onNotificationReceived {
    return FirebaseMessaging.onMessage.map(NotificationModel.fromRemoteMessage);
  }

  @override
  Stream<NotificationModel> get onNotificationOpened {
    return FirebaseMessaging.onMessageOpenedApp.map(NotificationModel.fromRemoteMessage);
  }

  @override
  Future<NotificationModel?> getInitialNotification() async {
    final message = await _firebaseMessaging.getInitialMessage();

    if (message == null) {
      return null;
    }

    return NotificationModel.fromRemoteMessage(message);
  }
}
