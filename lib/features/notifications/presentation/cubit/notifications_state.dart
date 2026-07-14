part of 'notifications_cubit.dart';

sealed class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => [];
}

final class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

final class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

final class NotificationsReady extends NotificationsState {
  const NotificationsReady();
}

final class NotificationReceived extends NotificationsState {
  const NotificationReceived({required this.notification, required this.eventId});

  final NotificationEntity notification;

  /// Allows identical notifications to be emitted more than once.
  final int eventId;

  @override
  List<Object?> get props => [notification, eventId];
}

final class NotificationOpened extends NotificationsState {
  const NotificationOpened({required this.notification, required this.eventId});

  final NotificationEntity notification;
  final int eventId;

  @override
  List<Object?> get props => [notification, eventId];
}

final class NotificationsFailure extends NotificationsState {
  const NotificationsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
