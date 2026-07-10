import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/features/movements/data/datasources/users_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/models/public_user_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late Dio dio;
  late UsersRemoteDataSource dataSource;

  const userJson = <String, dynamic>{
    'id': 'user-1',
    'name': 'Luis Rojas',
    'phoneNumber': '999999999',
    'email': 'luis@ligo.com',
  };

  setUp(() {
    dio = MockDio();
    dataSource = UsersRemoteDataSourceImpl(dio);
  });

  group('findByPhone', () {
    test('debe llamar GET /users/by-phone con el número y devolver PublicUserModel', () async {
      when(
        () => dio.get<Map<String, dynamic>>('/users/by-phone', queryParameters: {'phoneNumber': '999999999'}),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/users/by-phone'),
          statusCode: 200,
          data: userJson,
        ),
      );

      final result = await dataSource.findByPhone('999999999');

      expect(result, isA<PublicUserModel>());
      expect(result.id, 'user-1');
      expect(result.name, 'Luis Rojas');
      expect(result.phoneNumber, '999999999');

      verify(
        () => dio.get<Map<String, dynamic>>('/users/by-phone', queryParameters: {'phoneNumber': '999999999'}),
      ).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException cuando la petición falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/users/by-phone'),
        type: DioExceptionType.badResponse,
      );

      when(
        () => dio.get<Map<String, dynamic>>('/users/by-phone', queryParameters: {'phoneNumber': '999999999'}),
      ).thenThrow(exception);

      expect(() => dataSource.findByPhone('999999999'), throwsA(same(exception)));

      verify(
        () => dio.get<Map<String, dynamic>>('/users/by-phone', queryParameters: {'phoneNumber': '999999999'}),
      ).called(1);

      verifyNoMoreInteractions(dio);
    });
  });

  group('findCounterpartyByMovementId', () {
    test('debe llamar GET /movements/:id/counterparty y devolver PublicUserModel', () async {
      when(() => dio.get<Map<String, dynamic>>('/movements/movement-1/counterparty')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/movements/movement-1/counterparty'),
          statusCode: 200,
          data: userJson,
        ),
      );

      final result = await dataSource.findCounterpartyByMovementId('movement-1');

      expect(result, isA<PublicUserModel>());
      expect(result.id, 'user-1');
      expect(result.name, 'Luis Rojas');
      expect(result.phoneNumber, '999999999');

      verify(() => dio.get<Map<String, dynamic>>('/movements/movement-1/counterparty')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException cuando la petición falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/movements/movement-1/counterparty'),
        type: DioExceptionType.connectionError,
      );

      when(() => dio.get<Map<String, dynamic>>('/movements/movement-1/counterparty')).thenThrow(exception);

      expect(() => dataSource.findCounterpartyByMovementId('movement-1'), throwsA(same(exception)));

      verify(() => dio.get<Map<String, dynamic>>('/movements/movement-1/counterparty')).called(1);

      verifyNoMoreInteractions(dio);
    });
  });
}
