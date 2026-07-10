import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';

class ErrorHandler {
  const ErrorHandler._();

  static Failure handle(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;

      return Failure(message: _extractMessage(data) ?? _mapDioException(error), statusCode: error.response?.statusCode);
    }

    return Failure(message: 'Ha ocurrido un error inesperado.');
  }

  static String _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
        return 'No fue posible conectarse al servidor. Verifique su conexión a Internet e inténtelo nuevamente.';

      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'La solicitud tardó demasiado. Inténtelo nuevamente.';

      case DioExceptionType.badCertificate:
        return 'No fue posible establecer una conexión segura con el servidor.';

      case DioExceptionType.cancel:
        return 'La solicitud fue cancelada.';

      case DioExceptionType.badResponse:
        return 'Ha ocurrido un error al procesar la solicitud.';

      case DioExceptionType.unknown:
      default:
        return 'Ha ocurrido un error inesperado. Inténtelo nuevamente.';
    }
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
