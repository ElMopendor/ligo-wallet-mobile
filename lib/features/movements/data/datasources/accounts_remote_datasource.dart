import 'package:dio/dio.dart';
import 'package:ligo_wallet_app/features/movements/data/models/account_model.dart';

/// Defines the contract for remote account-related operations.
///
/// Implementations are responsible for communicating with the accounts
/// REST API.
abstract class AccountsRemoteDataSource {
  /// Returns the account associated with the authenticated user.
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
