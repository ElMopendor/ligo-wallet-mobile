import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/payment_token_model.dart';
import 'package:ligo_wallet_app/features/movements/data/models/public_user_model.dart';

abstract class PaymentTokenRemoteDataSource {
  Future<PaymentTokenModel> getMyPaymentToken();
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
    final response = await _dio.get<Map<String, dynamic>>(
      '/payment-token/$token/receiver',
    );

    return PublicUserModel.fromJson(response.data!);
  }
}
