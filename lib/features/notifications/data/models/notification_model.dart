import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:ligo_wallet_app/features/movements/data/models/movement_model.dart';
import 'package:ligo_wallet_app/features/notifications/domain/entities/notification_entity.dart';
import 'package:ligo_wallet_app/features/notifications/domain/enums/notification_type.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({required super.title, required super.body, required super.type, super.movement});

  factory NotificationModel.fromRemoteMessage(RemoteMessage message) {
    final data = message.data;

    return NotificationModel(
      title: message.notification?.title?.trim().isNotEmpty == true
          ? message.notification!.title!.trim()
          : 'Nueva notificación',
      body: message.notification?.body?.trim().isNotEmpty == true
          ? message.notification!.body!.trim()
          : 'Tienes una nueva notificación.',
      type: NotificationType.fromValue(data['type']),
      movement: _parseMovement(data['movement']),
    );
  }

  static MovementModel? _parseMovement(String? rawMovement) {
    if (rawMovement == null || rawMovement.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(rawMovement);

      if (decoded is! Map) {
        return null;
      }

      return MovementModel.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }
}
