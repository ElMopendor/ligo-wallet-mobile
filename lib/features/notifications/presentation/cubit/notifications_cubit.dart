import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/entities/notification_entity.dart';
import 'package:ligo_wallet_app/features/notifications/domain/usecases/handle_notification_usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/usecases/initialize_notifications_usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/usecases/register_device_token_usecase.dart';

part 'notifications_state.dart';

/// Manages push notification initialization, registration and events.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required this.initializeNotificationsUseCase,
    required this.registerDeviceTokenUseCase,
    required this.handleNotificationUseCase,
  }) : super(const NotificationsInitial());

  final InitializeNotificationsUseCase initializeNotificationsUseCase;
  final RegisterDeviceTokenUseCase registerDeviceTokenUseCase;
  final HandleNotificationUseCase handleNotificationUseCase;

  StreamSubscription<NotificationEntity>? _receivedSubscription;
  StreamSubscription<NotificationEntity>? _openedSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;

  bool _initialized = false;
  bool _deviceRegistrationEnabled = false;
  int _eventId = 0;

  Future<void> initialize() async {
    if (_initialized) return;

    emit(const NotificationsLoading());

    final result = await initializeNotificationsUseCase(const NoParams());

    await result.fold(
      (failure) async {
        emit(NotificationsFailure(failure.message));
      },
      (_) async {
        _initialized = true;
        _subscribeToNotificationEvents();

        emit(const NotificationsReady());

        await _handleInitialNotification();
      },
    );
  }

  /// Registers the device after the user has authenticated.
  Future<void> registerDevice() async {
    _deviceRegistrationEnabled = true;

    final result = await registerDeviceTokenUseCase(RegisterDeviceTokenParams(platform: _platform));

    result.fold((failure) => emit(NotificationsFailure(failure.message)), (_) {
      if (state is NotificationsFailure) {
        emit(const NotificationsReady());
      }
    });
  }

  /// Prevents token refresh events from being registered after logout.
  void disableDeviceRegistration() {
    _deviceRegistrationEnabled = false;
  }

  /// Clears the last presentation event after the UI handles it.
  void clearNotification() {
    emit(const NotificationsReady());
  }

  void _subscribeToNotificationEvents() {
    _receivedSubscription = handleNotificationUseCase.onNotificationReceived.listen(_onNotificationReceived);

    _openedSubscription = handleNotificationUseCase.onNotificationOpened.listen(_onNotificationOpened);

    _tokenRefreshSubscription = handleNotificationUseCase.onTokenRefresh.listen(_onTokenRefresh);
  }

  Future<void> _handleInitialNotification() async {
    final result = await handleNotificationUseCase(const NoParams());

    result.fold((failure) => emit(NotificationsFailure(failure.message)), (notification) {
      if (notification != null) {
        _onNotificationOpened(notification);
      }
    });
  }

  void _onNotificationReceived(NotificationEntity notification) {
    emit(NotificationReceived(notification: notification, eventId: ++_eventId));
  }

  void _onNotificationOpened(NotificationEntity notification) {
    emit(NotificationOpened(notification: notification, eventId: ++_eventId));
  }

  void _onTokenRefresh(String token) {
    if (!_deviceRegistrationEnabled) return;

    unawaited(_registerRefreshedToken(token));
  }

  Future<void> _registerRefreshedToken(String token) async {
    final result = await registerDeviceTokenUseCase(RegisterDeviceTokenParams(token: token, platform: _platform));

    result.fold((failure) => emit(NotificationsFailure(failure.message)), (_) {});
  }

  String get _platform {
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'ANDROID',
      TargetPlatform.iOS => 'IOS',
      TargetPlatform.macOS => 'MACOS',
      TargetPlatform.windows => 'WINDOWS',
      TargetPlatform.linux => 'LINUX',
      TargetPlatform.fuchsia => 'UNKNOWN',
    };
  }

  @override
  Future<void> close() async {
    await Future.wait([
      _receivedSubscription?.cancel() ?? Future<void>.value(),
      _openedSubscription?.cancel() ?? Future<void>.value(),
      _tokenRefreshSubscription?.cancel() ?? Future<void>.value(),
    ]);

    return super.close();
  }
}
