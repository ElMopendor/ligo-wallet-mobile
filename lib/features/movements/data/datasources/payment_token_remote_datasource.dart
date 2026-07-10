import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/payment_token_model.dart';
import 'package:ligo_wallet_app/features/movements/data/models/public_user_model.dart';

/// Defines the contract for remote payment token operations.
///
/// Implementations are responsible for communicating with the payment tokens
/// REST API.
abstract class PaymentTokenRemoteDataSource {
  /// Returns the payment token associated with the authenticated user.
  Future<PaymentTokenModel> getMyPaymentToken();

  /// Returns the receiver associated with the provided payment token.
  Future<PublicUserModel> findReceiverByToken(String token);
}

class PaymentTokenRemoteDataSourceImpl implements PaymentTokenRemoteDataSource {
  const PaymentTokenRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PaymentTokenModel> getMyPaymentToken() async {
    final response = await _dio.get<Map<String, dynamic>>('/payment-token/me');

    return PaymentTokenModel.fromJson(response.data!);
  }

  @override
  Future<PublicUserModel> findReceiverByToken(String token) async {
    final response = await _dio.get<Map<String, dynamic>>('/payment-token/$token/receiver');

    return PublicUserModel.fromJson(response.data!);
  }
}
