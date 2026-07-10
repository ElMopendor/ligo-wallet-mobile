import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movement_model.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movements_page_model.dart';

abstract class MovementsRemoteDataSource {
  Future<MovementsPageModel> getMovements({
    String? search,
    String? type,
    String? status,
    int page = 1,
    int? limit = 20,
  });

  Future<MovementModel> getMovementDetail(String id);

  Future<MovementModel> transferMoney({
    required String receiverUserId,
    required double amount,
  });
}

class MovementsRemoteDataSourceImpl implements MovementsRemoteDataSource {
  MovementsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<MovementsPageModel> getMovements({
    String? search,
    String? type,
    String? status,
    int page = 1,
    int? limit = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movements',
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (type != null && type.isNotEmpty) 'type': type,
        if (status != null && status.isNotEmpty) 'status': status,
        'page': page,
        'limit': ?limit,
      },
    );

    return MovementsPageModel.fromJson(response.data!);
  }

  @override
  Future<MovementModel> getMovementDetail(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/movements/$id');

    return MovementModel.fromJson(response.data!);
  }

  @override
  Future<MovementModel> transferMoney({
    required String receiverUserId,
    required double amount,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/movements/transfer',
      data: {
        'receiverUserId': receiverUserId,
        'amount': amount.toStringAsFixed(2),
        'description': 'Transferencia',
      },
    );

    return MovementModel.fromJson(
      response.data!['movement'] as Map<String, dynamic>,
    );
  }
}
