import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/account_model.dart';

abstract class AccountsRemoteDataSource {
  Future<AccountModel> getMyAccount();
}

class AccountsRemoteDataSourceImpl implements AccountsRemoteDataSource {
  const AccountsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AccountModel> getMyAccount() async {
    final response = await _dio.get<Map<String, dynamic>>('/accounts/me');

    return AccountModel.fromJson(response.data!);
  }
}
