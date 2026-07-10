import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/enums/movement_status.dart';
import 'package:ligo_wallet_app/features/movements/domain/enums/movement_type.dart';

class MovementModel extends MovementEntity {
  const MovementModel({
    required super.id,
    required super.description,
    required super.amount,
    required super.type,
    required super.status,
    required super.category,
    required super.createdAt,
    super.reference,
  });

  factory MovementModel.fromJson(Map<String, dynamic> json) {
    return MovementModel(
      id: json['id'] as String,
      description: json['description'] as String,
      amount: double.parse(json['amount'].toString()),
      type: MovementType.fromValue(json['type'] as String),
      status: MovementStatus.fromValue(json['status'] as String),
      category: json['category'] as String,
      reference: json['reference'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
