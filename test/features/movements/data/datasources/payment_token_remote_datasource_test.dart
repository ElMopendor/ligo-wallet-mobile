import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/features/movements/data/datasources/payment_token_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/models/payment_token_model.dart';
import 'package:ligo_wallet_app/features/movements/data/models/public_user_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late Dio dio;
  late PaymentTokenRemoteDataSource dataSource;

  const token = 'testing-token';

  const publicUserJson = <String, dynamic>{
    'id': 'testing-id',
    'name': 'Genaro Rojas',
    'email': 'genaro@ligo.com',
    'phoneNumber': '974242424',
  };

  const paymentTokenJson = <String, dynamic>{'token': token, 'receiver': publicUserJson};

  setUp(() {
    dio = MockDio();
    dataSource = PaymentTokenRemoteDataSourceImpl(dio);
  });

  group('getMyPaymentToken', () {
    test('debe llamar GET /payment-token/me y devolver PaymentTokenModel', () async {
      when(() => dio.get<Map<String, dynamic>>('/payment-token/me')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/payment-token/me'),
          statusCode: 200,
          data: paymentTokenJson,
        ),
      );

      final result = await dataSource.getMyPaymentToken();

      expect(result, isA<PaymentTokenModel>());
      expect(result.token, token);
      expect(result.receiver, isA<PublicUserModel>());
      expect(result.receiver.id, 'testing-id');
      expect(result.receiver.name, 'Genaro Rojas');
      expect(result.receiver.email, 'genaro@ligo.com');
      expect(result.receiver.phoneNumber, '974242424');

      verify(() => dio.get<Map<String, dynamic>>('/payment-token/me')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException cuando la petición falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/payment-token/me'),
        response: Response<void>(requestOptions: RequestOptions(path: '/payment-token/me'), statusCode: 401),
        type: DioExceptionType.badResponse,
      );

      when(() => dio.get<Map<String, dynamic>>('/payment-token/me')).thenThrow(exception);

      expect(dataSource.getMyPaymentToken, throwsA(same(exception)));

      verify(() => dio.get<Map<String, dynamic>>('/payment-token/me')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException por error de conexión', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/payment-token/me'),
        type: DioExceptionType.connectionError,
      );

      when(() => dio.get<Map<String, dynamic>>('/payment-token/me')).thenThrow(exception);

      expect(dataSource.getMyPaymentToken, throwsA(same(exception)));

      verify(() => dio.get<Map<String, dynamic>>('/payment-token/me')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe lanzar TypeError si el receiver viene incompleto en el JSON', () async {
      const invalidJson = <String, dynamic>{
        'token': token,
        'receiver': <String, dynamic>{'id': 'testing-id'}, // faltan name, email, phoneNumber
      };

      when(() => dio.get<Map<String, dynamic>>('/payment-token/me')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/payment-token/me'),
          statusCode: 200,
          data: invalidJson,
        ),
      );

      expect(dataSource.getMyPaymentToken, throwsA(isA<TypeError>()));
    });
  });

  group('findReceiverByToken', () {
    test('debe llamar GET /payment-token/{token}/receiver y devolver PublicUserModel', () async {
      when(() => dio.get<Map<String, dynamic>>('/payment-token/$token/receiver')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/payment-token/$token/receiver'),
          statusCode: 200,
          data: publicUserJson,
        ),
      );

      final result = await dataSource.findReceiverByToken(token);

      expect(result, isA<PublicUserModel>());
      expect(result.id, 'testing-id');
      expect(result.name, 'Genaro Rojas');
      expect(result.email, 'genaro@ligo.com');
      expect(result.phoneNumber, '974242424');

      verify(() => dio.get<Map<String, dynamic>>('/payment-token/$token/receiver')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe usar el token correcto en la URL cuando cambia', () async {
      const otherToken = 'otro-token-123';

      when(() => dio.get<Map<String, dynamic>>('/payment-token/$otherToken/receiver')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/payment-token/$otherToken/receiver'),
          statusCode: 200,
          data: publicUserJson,
        ),
      );

      await dataSource.findReceiverByToken(otherToken);

      verify(() => dio.get<Map<String, dynamic>>('/payment-token/$otherToken/receiver')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException cuando el token no existe (404)', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/payment-token/$token/receiver'),
        response: Response<void>(
          requestOptions: RequestOptions(path: '/payment-token/$token/receiver'),
          statusCode: 404,
        ),
        type: DioExceptionType.badResponse,
      );

      when(() => dio.get<Map<String, dynamic>>('/payment-token/$token/receiver')).thenThrow(exception);

      expect(() => dataSource.findReceiverByToken(token), throwsA(same(exception)));

      verify(() => dio.get<Map<String, dynamic>>('/payment-token/$token/receiver')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException por error de conexión', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/payment-token/$token/receiver'),
        type: DioExceptionType.connectionError,
      );

      when(() => dio.get<Map<String, dynamic>>('/payment-token/$token/receiver')).thenThrow(exception);

      expect(() => dataSource.findReceiverByToken(token), throwsA(same(exception)));

      verify(() => dio.get<Map<String, dynamic>>('/payment-token/$token/receiver')).called(1);

      verifyNoMoreInteractions(dio);
    });
  });
}
