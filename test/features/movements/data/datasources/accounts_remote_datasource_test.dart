import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/features/movements/data/datasources/accounts_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/models/account_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late Dio dio;
  late AccountsRemoteDataSource dataSource;

  setUp(() {
    dio = MockDio();
    dataSource = AccountsRemoteDataSourceImpl(dio);
  });

  group('getMyAccount', () {
    test('debe llamar GET /accounts/me y devolver AccountModel', () async {
      const responseJson = <String, dynamic>{'id': 'account-1', 'currency': 'PEN', 'availableBalance': '1250.50'};

      when(() => dio.get<Map<String, dynamic>>('/accounts/me')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/accounts/me'),
          statusCode: 200,
          data: responseJson,
        ),
      );

      final result = await dataSource.getMyAccount();

      expect(result, isA<AccountModel>());
      expect(result.id, 'account-1');
      expect(result.currency, 'PEN');
      expect(result.availableBalance, 1250.50);

      verify(() => dio.get<Map<String, dynamic>>('/accounts/me')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe convertir availableBalance numérico a double', () async {
      const responseJson = <String, dynamic>{'id': 'account-1', 'currency': 'PEN', 'availableBalance': 900};

      when(() => dio.get<Map<String, dynamic>>('/accounts/me')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/accounts/me'),
          statusCode: 200,
          data: responseJson,
        ),
      );

      final result = await dataSource.getMyAccount();

      expect(result.availableBalance, 900.0);
    });

    test('debe propagar DioException cuando la petición falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/accounts/me'),
        response: Response<void>(requestOptions: RequestOptions(path: '/accounts/me'), statusCode: 401),
        type: DioExceptionType.badResponse,
      );

      when(() => dio.get<Map<String, dynamic>>('/accounts/me')).thenThrow(exception);

      expect(dataSource.getMyAccount, throwsA(same(exception)));

      verify(() => dio.get<Map<String, dynamic>>('/accounts/me')).called(1);

      verifyNoMoreInteractions(dio);
    });
  });
}
