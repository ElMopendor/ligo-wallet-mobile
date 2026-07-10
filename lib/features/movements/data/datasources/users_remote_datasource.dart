import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/public_user_model.dart';

/// Defines the contract for remote user-related operations.
///
/// Implementations are responsible for communicating with the users
/// REST API.
abstract class UsersRemoteDataSource {
  /// Returns the public information of a user identified by phone number.
  Future<PublicUserModel> findByPhone(String phoneNumber);

  /// Returns the counterparty associated with a movement.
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
  Future<PublicUserModel> findCounterpartyByMovementId(String movementId) async {
    final response = await _dio.get<Map<String, dynamic>>('/movements/$movementId/counterparty');

    return PublicUserModel.fromJson(response.data!);
  }
}
