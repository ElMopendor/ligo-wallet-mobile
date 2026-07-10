import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';

class ErrorHandler {
  const ErrorHandler._();

  static Failure handle(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;

      return Failure(
        message: _extractMessage(data) ?? error.message ?? 'Network error',
        statusCode: error.response?.statusCode,
      );
    }

    return Failure(message: error.toString());
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];

      if (message is String) return message;
      if (message is List && message.isNotEmpty) {
        return message.first.toString();
      }
    }

    return null;
  }
}
