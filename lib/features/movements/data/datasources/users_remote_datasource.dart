import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/public_user_model.dart';

abstract class UsersRemoteDataSource {
  Future<PublicUserModel> findByPhone(String phoneNumber);
  Future<PublicUserModel> findCounterpartyByMovementId(String movementId);
}

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  const UsersRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PublicUserModel> findByPhone(String phoneNumber) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/users/by-phone',
      queryParameters: {'phoneNumber': phoneNumber},
    );

    return PublicUserModel.fromJson(response.data!);
  }

  @override
  Future<PublicUserModel> findCounterpartyByMovementId(
    String movementId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movements/$movementId/counterparty',
    );

    return PublicUserModel.fromJson(response.data!);
  }
}
