import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/storage/secure_storage_service.dart';
import 'package:ligo_wallet_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ligo_wallet_app/features/auth/data/models/auth_response_model.dart';
import 'package:ligo_wallet_app/features/auth/data/models/user_model.dart';
import 'package:ligo_wallet_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

class MockAuthResponseModel extends Mock implements AuthResponseModel {}

class MockUserModel extends Mock implements UserModel {}

void main() {
  late AuthRemoteDataSource remoteDataSource;
  late SecureStorageService storageService;
  late AuthRepository repository;

  late AuthResponseModel authResponse;
  late UserModel user;

  const identifier = 'demo@ligo.com';
  const password = 'Password123';
  const accessToken = 'access-token';
  const refreshToken = 'refresh-token';

  setUp(() {
    remoteDataSource = MockAuthRemoteDataSource();
    storageService = MockSecureStorageService();

    authResponse = MockAuthResponseModel();
    user = MockUserModel();

    repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource, storageService: storageService);
  });

  group('login', () {
    test('debe guardar los tokens y devolver el usuario cuando el login es exitoso', () async {
      when(
        () => remoteDataSource.login(identifier: identifier, password: password),
      ).thenAnswer((_) async => authResponse);

      when(() => authResponse.accessToken).thenReturn(accessToken);
      when(() => authResponse.refreshToken).thenReturn(refreshToken);
      when(() => authResponse.user).thenReturn(user);

      when(
        () => storageService.saveTokens(accessToken: accessToken, refreshToken: refreshToken),
      ).thenAnswer((_) async {});

      final result = await repository.login(identifier: identifier, password: password);

      expect(result.isRight(), isTrue);

      result.fold((_) => fail('Se esperaba Right'), (resultUser) => expect(resultUser, same(user)));

      verify(() => remoteDataSource.login(identifier: identifier, password: password)).called(1);

      verify(() => storageService.saveTokens(accessToken: accessToken, refreshToken: refreshToken)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
      verifyNoMoreInteractions(storageService);
    });

    test('debe devolver Left y no guardar tokens cuando el login falla', () async {
      final exception = Exception('Login failed');

      when(() => remoteDataSource.login(identifier: identifier, password: password)).thenThrow(exception);

      final result = await repository.login(identifier: identifier, password: password);

      expect(result.isLeft(), isTrue);

      verify(() => remoteDataSource.login(identifier: identifier, password: password)).called(1);

      verifyNever(
        () => storageService.saveTokens(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
        ),
      );

      verifyNoMoreInteractions(remoteDataSource);
      verifyNoMoreInteractions(storageService);
    });

    test('debe devolver Left cuando falla el guardado de tokens', () async {
      when(
        () => remoteDataSource.login(identifier: identifier, password: password),
      ).thenAnswer((_) async => authResponse);

      when(() => authResponse.accessToken).thenReturn(accessToken);
      when(() => authResponse.refreshToken).thenReturn(refreshToken);
      when(() => authResponse.user).thenReturn(user);

      when(
        () => storageService.saveTokens(accessToken: accessToken, refreshToken: refreshToken),
      ).thenThrow(Exception('Storage failed'));

      final result = await repository.login(identifier: identifier, password: password);

      expect(result.isLeft(), isTrue);

      verify(() => storageService.saveTokens(accessToken: accessToken, refreshToken: refreshToken)).called(1);
    });
  });

  group('register', () {
    test('debe devolver Right(unit) cuando el registro es exitoso', () async {
      when(
        () => remoteDataSource.register(
          name: 'Luis Rojas',
          email: 'luis@ligo.com',
          phoneNumber: '999999999',
          password: password,
        ),
      ).thenAnswer((_) async {});

      final result = await repository.register(
        name: 'Luis Rojas',
        email: 'luis@ligo.com',
        phoneNumber: '999999999',
        password: password,
      );

      expect(result, const Right(unit));

      verify(
        () => remoteDataSource.register(
          name: 'Luis Rojas',
          email: 'luis@ligo.com',
          phoneNumber: '999999999',
          password: password,
        ),
      ).called(1);

      verifyNoMoreInteractions(remoteDataSource);
      verifyZeroInteractions(storageService);
    });

    test('debe devolver Left cuando el registro falla', () async {
      when(
        () => remoteDataSource.register(
          name: any(named: 'name'),
          email: any(named: 'email'),
          phoneNumber: any(named: 'phoneNumber'),
          password: any(named: 'password'),
        ),
      ).thenThrow(Exception('Register failed'));

      final result = await repository.register(
        name: 'Luis Rojas',
        email: 'luis@ligo.com',
        phoneNumber: '999999999',
        password: password,
      );

      expect(result.isLeft(), isTrue);

      verifyZeroInteractions(storageService);
    });
  });

  group('getCurrentUser', () {
    test('debe devolver el usuario y conservar los tokens cuando /me responde correctamente', () async {
      when(() => remoteDataSource.me()).thenAnswer((_) async => user);

      final result = await repository.getCurrentUser();

      expect(result.isRight(), isTrue);

      result.fold((_) => fail('Se esperaba Right'), (resultUser) => expect(resultUser, same(user)));

      verify(() => remoteDataSource.me()).called(1);
      verifyNever(() => storageService.clearTokens());

      verifyNoMoreInteractions(remoteDataSource);
      verifyNoMoreInteractions(storageService);
    });

    test('debe limpiar los tokens y devolver Left cuando /me falla', () async {
      when(() => remoteDataSource.me()).thenThrow(Exception('Unauthorized'));

      when(() => storageService.clearTokens()).thenAnswer((_) async {});

      final result = await repository.getCurrentUser();

      expect(result.isLeft(), isTrue);

      verify(() => remoteDataSource.me()).called(1);
      verify(() => storageService.clearTokens()).called(1);

      verifyNoMoreInteractions(remoteDataSource);
      verifyNoMoreInteractions(storageService);
    });
  });

  group('logout', () {
    test('debe cerrar la sesión remota, limpiar tokens y devolver Right cuando existe refresh token', () async {
      when(() => storageService.getRefreshToken()).thenAnswer((_) async => refreshToken);

      when(() => remoteDataSource.logout(refreshToken: refreshToken)).thenAnswer((_) async {});

      when(() => storageService.clearTokens()).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result, const Right(null));

      verify(() => storageService.getRefreshToken()).called(1);

      verify(() => remoteDataSource.logout(refreshToken: refreshToken)).called(1);

      verify(() => storageService.clearTokens()).called(1);

      verifyNoMoreInteractions(remoteDataSource);
      verifyNoMoreInteractions(storageService);
    });

    test('debe omitir el logout remoto y limpiar tokens cuando no existe refresh token', () async {
      when(() => storageService.getRefreshToken()).thenAnswer((_) async => null);

      when(() => storageService.clearTokens()).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result, const Right(null));

      verify(() => storageService.getRefreshToken()).called(1);

      verifyNever(() => remoteDataSource.logout(refreshToken: any(named: 'refreshToken')));

      verify(() => storageService.clearTokens()).called(1);

      verifyNoMoreInteractions(remoteDataSource);
      verifyNoMoreInteractions(storageService);
    });

    test('debe limpiar los tokens y devolver Left cuando falla el logout remoto', () async {
      when(() => storageService.getRefreshToken()).thenAnswer((_) async => refreshToken);

      when(() => remoteDataSource.logout(refreshToken: refreshToken)).thenThrow(Exception('Logout failed'));

      when(() => storageService.clearTokens()).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result.isLeft(), isTrue);

      verify(() => storageService.getRefreshToken()).called(1);

      verify(() => remoteDataSource.logout(refreshToken: refreshToken)).called(1);

      verify(() => storageService.clearTokens()).called(1);

      verifyNoMoreInteractions(remoteDataSource);
      verifyNoMoreInteractions(storageService);
    });
  });
}
