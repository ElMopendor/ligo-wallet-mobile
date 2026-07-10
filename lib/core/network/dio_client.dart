import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/core/auth/token_refresh_handler.dart';
import 'package:ligo_wallet_app/core/network/dio_factory.dart';
import 'package:ligo_wallet_app/core/session/session_manager.dart';
import 'package:ligo_wallet_app/core/storage/secure_storage_service.dart';

class DioClient {
  DioClient(
    this._storageService,
    this._sessionManager,
    this._authTokenRefreshHandler,
  ) {
    dio = DioFactory.create();

    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final SecureStorageService _storageService;
  final SessionManager _sessionManager;
  final AuthTokenRefreshHandler _authTokenRefreshHandler;

  late final Dio dio;

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storageService.getAccessToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (error.response?.statusCode != 401) {
      return handler.next(error);
    }

    final refreshed = await _authTokenRefreshHandler.refreshToken();

    if (!refreshed) {
      await _sessionManager.forceLogout();
      return handler.next(error);
    }

    final accessToken = await _storageService.getAccessToken();

    final requestOptions = error.requestOptions;
    requestOptions.headers['Authorization'] = 'Bearer $accessToken';

    final retryResponse = await dio.fetch<dynamic>(requestOptions);

    return handler.resolve(retryResponse);
  }
}
