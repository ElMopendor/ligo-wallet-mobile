import 'package:equatable/equatable.dart';

import 'movement_entity.dart';

class MovementsPageEntity extends Equatable {
  const MovementsPageEntity({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<MovementEntity> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  @override
  List<Object?> get props => [items, page, limit, total, totalPages];
}
