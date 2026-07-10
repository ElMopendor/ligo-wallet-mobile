import 'package:ligo_wallet_app/features/movements/domain/entities/movements_page_entity.dart';
import 'movement_model.dart';

class MovementsPageModel extends MovementsPageEntity {
  const MovementsPageModel({
    required super.items,
    required super.page,
    required super.limit,
    required super.total,
    required super.totalPages,
  });

  factory MovementsPageModel.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>;

    return MovementsPageModel(
      items: (json['items'] as List<dynamic>)
          .map((item) => MovementModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: meta['page'] as int,
      limit: meta['limit'] as int,
      total: meta['total'] as int,
      totalPages: meta['totalPages'] as int,
    );
  }
}
