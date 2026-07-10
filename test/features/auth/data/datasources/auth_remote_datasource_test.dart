import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ligo_wallet_app/features/auth/data/models/auth_response_model.dart';
import 'package:ligo_wallet_app/features/auth/data/models/user_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late Dio dio;
  late AuthRemoteDataSource dataSource;

  const identifier = 'demo@ligo.com';
  const password = 'Password123';
  const refreshToken = 'refresh-token';

  const userJson = <String, dynamic>{
    'id': 'c5e7122d-b69e-4860-a259-64ba688a8a6e',
    'name': 'Usuario Demo',
    'email': 'demo@ligo.com',
    'phoneNumber': '999999999',
    'role': 'USER',
  };

  const authResponseJson = <String, dynamic>{
    'accessToken': 'access-token',
    'refreshToken': refreshToken,
    'user': userJson,
  };

  setUp(() {
    dio = MockDio();
    dataSource = AuthRemoteDataSourceImpl(dio);
  });

  group('login', () {
    test('debe llamar POST /auth/login con identifier y password', () async {
      when(() => dio.post<Map<String, dynamic>>(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 200,
          data: authResponseJson,
        ),
      );

      await dataSource.login(identifier: identifier, password: password);

      verify(
        () => dio.post<Map<String, dynamic>>('/auth/login', data: {'identifier': identifier, 'password': password}),
      ).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe convertir la respuesta en AuthResponseModel', () async {
      when(() => dio.post<Map<String, dynamic>>(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 200,
          data: authResponseJson,
        ),
      );

      final result = await dataSource.login(identifier: identifier, password: password);

      expect(result, isA<AuthResponseModel>());

      // Ajusta estos nombres si tu modelo usa otros getters.
      expect(result.accessToken, 'access-token');
      expect(result.refreshToken, refreshToken);
      expect(result.user.email, identifier);
    });

    test('debe propagar DioException cuando la petición falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        response: Response<void>(requestOptions: RequestOptions(path: '/auth/login'), statusCode: 401),
        type: DioExceptionType.badResponse,
      );

      when(() => dio.post<Map<String, dynamic>>(any(), data: any(named: 'data'))).thenThrow(exception);

      expect(() => dataSource.login(identifier: identifier, password: password), throwsA(same(exception)));
    });
  });

  group('register', () {
    test('debe llamar POST /auth/register con todos los datos', () async {
      when(() => dio.post<Map<String, dynamic>>(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/auth/register'),
          statusCode: 201,
          data: const {},
        ),
      );

      await dataSource.register(
        name: 'Luis Rojas',
        email: 'luis@ligo.com',
        phoneNumber: '999999999',
        password: password,
      );

      verify(
        () => dio.post<Map<String, dynamic>>(
          '/auth/register',
          data: {'name': 'Luis Rojas', 'email': 'luis@ligo.com', 'phoneNumber': '999999999', 'password': password},
        ),
      ).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException cuando el registro falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/auth/register'),
        type: DioExceptionType.connectionError,
      );

      when(() => dio.post<Map<String, dynamic>>(any(), data: any(named: 'data'))).thenThrow(exception);

      expect(
        () => dataSource.register(
          name: 'Luis Rojas',
          email: 'luis@ligo.com',
          phoneNumber: '999999999',
          password: password,
        ),
        throwsA(same(exception)),
      );
    });
  });

  group('me', () {
    test('debe llamar GET /auth/me y convertir la respuesta en UserModel', () async {
      when(() => dio.get<Map<String, dynamic>>('/auth/me')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/auth/me'),
          statusCode: 200,
          data: userJson,
        ),
      );

      final result = await dataSource.me();

      expect(result, isA<UserModel>());

      // Ajusta estos campos si UserModel usa otros nombres.
      expect(result.id, userJson['id']);
      expect(result.name, userJson['name']);
      expect(result.email, userJson['email']);

      verify(() => dio.get<Map<String, dynamic>>('/auth/me')).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException cuando /auth/me falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/auth/me'),
        response: Response<void>(requestOptions: RequestOptions(path: '/auth/me'), statusCode: 401),
        type: DioExceptionType.badResponse,
      );

      when(() => dio.get<Map<String, dynamic>>('/auth/me')).thenThrow(exception);

      expect(dataSource.me, throwsA(same(exception)));
    });
  });

  group('logout', () {
    test('debe llamar POST /auth/logout enviando el refresh token', () async {
      when(
        () => dio.post<void>(any(), data: any(named: 'data')),
      ).thenAnswer((_) async => Response<void>(requestOptions: RequestOptions(path: '/auth/logout'), statusCode: 204));

      await dataSource.logout(refreshToken: refreshToken);

      verify(() => dio.post<void>('/auth/logout', data: {'refreshToken': refreshToken})).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe propagar DioException cuando el logout falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/auth/logout'),
        type: DioExceptionType.connectionError,
      );

      when(() => dio.post<void>(any(), data: any(named: 'data'))).thenThrow(exception);

      expect(() => dataSource.logout(refreshToken: refreshToken), throwsA(same(exception)));
    });
  });
}
