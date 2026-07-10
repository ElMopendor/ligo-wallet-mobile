import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movement_model.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movements_page_model.dart';

/// Defines the contract for remote movement-related operations.
///
/// Implementations are responsible for communicating with the movements
/// REST API.
abstract class MovementsRemoteDataSource {
  /// Returns a paginated list of movements.
  Future<MovementsPageModel> getMovements({
    String? search,
    String? type,
    String? status,
    int page = 1,
    int? limit = 20,
  });

  /// Returns the details of a specific movement.
  Future<MovementModel> getMovementDetail(String id);

  /// Transfers money to another user.
  Future<MovementModel> transferMoney({required String receiverUserId, required double amount});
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
  Future<MovementModel> transferMoney({required String receiverUserId, required double amount}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/movements/transfer',
      data: {'receiverUserId': receiverUserId, 'amount': amount.toStringAsFixed(2), 'description': 'Transferencia'},
    );

    return MovementModel.fromJson(response.data!['movement'] as Map<String, dynamic>);
  }
}
