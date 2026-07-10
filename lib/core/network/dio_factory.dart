import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/core/constants/app_constants.dart';

class DioFactory {
  const DioFactory._();

  static Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: const {'Content-Type': 'application/json'},
      ),
    );
  }
}
