import 'package:dio/dio.dart';

import '../models/auth_response_model.dart';
import '../models/user_model.dart';

/// Defines the contract for remote authentication operations.
///
/// Implementations are responsible for communicating with the authentication
/// REST API.
abstract class AuthRemoteDataSource {
  /// Authenticates a user using an email address or phone number.
  Future<AuthResponseModel> login({required String identifier, required String password});

  /// Registers a new user.
  Future<void> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  });

  /// Returns the authenticated user's profile.
  Future<UserModel> me();

  /// Ends the current authenticated session.
  Future<void> logout({required String refreshToken});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthResponseModel> login({required String identifier, required String password}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'identifier': identifier, 'password': password},
    );

    return AuthResponseModel.fromJson(response.data!);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {'name': name, 'email': email, 'phoneNumber': phoneNumber, 'password': password},
    );
  }

  @override
  Future<UserModel> me() async {
    final response = await _dio.get<Map<String, dynamic>>('/auth/me');

    return UserModel.fromJson(response.data!);
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    await _dio.post<void>('/auth/logout', data: {'refreshToken': refreshToken});
  }
}
