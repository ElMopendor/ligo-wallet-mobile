import 'package:equatable/equatable.dart';
import 'package:ligo_wallet_app/features/movements/domain/enums/movement_status.dart';
import 'package:ligo_wallet_app/features/movements/domain/enums/movement_type.dart';

class MovementEntity extends Equatable {
  const MovementEntity({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.status,
    required this.category,
    required this.createdAt,
    this.reference,
  });

  final String id;
  final String description;
  final double amount;
  final MovementType type;
  final MovementStatus status;
  final String category;
  final String? reference;
  final DateTime createdAt;

  bool get isIncome => type == MovementType.income;

  @override
  List<Object?> get props => [id, description, amount, type, status, category, reference, createdAt];
}
