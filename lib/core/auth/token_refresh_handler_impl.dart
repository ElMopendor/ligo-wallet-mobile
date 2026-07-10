import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:ligo_wallet_app/core/auth/token_refresh_handler.dart';
import 'package:ligo_wallet_app/core/network/dio_factory.dart';
import 'package:ligo_wallet_app/core/storage/secure_storage_service.dart';

class AuthTokenRefreshHandlerImpl implements AuthTokenRefreshHandler {
  AuthTokenRefreshHandlerImpl(this._storageService)
    : _dio = DioFactory.create();

  final SecureStorageService _storageService;
  final Dio _dio;

  Future<bool>? _refreshing;

  @override
  Future<bool> refreshToken() {
    final currentRefresh = _refreshing;

    if (currentRefresh != null) {
      return currentRefresh;
    }

    _refreshing = _refreshTokenInternal();

    return _refreshing!.whenComplete(() {
      _refreshing = null;
    });
  }

  Future<bool> _refreshTokenInternal() async {
    final refreshToken = await _storageService.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final data = response.data;

      if (data == null) return false;

      final accessToken = data['accessToken'] as String?;
      final newRefreshToken = data['refreshToken'] as String?;

      if (accessToken == null || newRefreshToken == null) {
        return false;
      }
      debugPrint('habemus tokens');
      await _storageService.saveTokens(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );

      return true;
    } catch (_) {
      return false;
    }
  }
}
