import 'package:equatable/equatable.dart';

import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/notifications/domain/enums/notification_type.dart';

class NotificationEntity extends Equatable {
  const NotificationEntity({required this.title, required this.body, required this.type, this.movement});

  final String title;
  final String body;
  final NotificationType type;
  final MovementEntity? movement;

  bool get hasMovement => movement != null;

  @override
  List<Object?> get props => [title, body, type, movement];
}
