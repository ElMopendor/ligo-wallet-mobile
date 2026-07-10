import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/users_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/models/public_user_model.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/users_repository_impl.dart';

class MockUsersRemoteDataSource extends Mock implements UsersRemoteDataSource {}

void main() {
  late UsersRemoteDataSource remoteDataSource;
  late UsersRepositoryImpl repository;

  const phoneNumber = '974242424';
  const movementId = 'movement-1';

  const userModel = PublicUserModel(
    id: 'testing-id',
    name: 'Genaro Rojas',
    email: 'genaro@ligo.com',
    phoneNumber: phoneNumber,
  );

  setUp(() {
    remoteDataSource = MockUsersRemoteDataSource();
    repository = UsersRepositoryImpl(remoteDataSource);
  });

  group('findByPhone', () {
    test('debe devolver Right(PublicUserEntity) cuando el datasource responde correctamente', () async {
      when(() => remoteDataSource.findByPhone(phoneNumber)).thenAnswer((_) async => userModel);

      final result = await repository.findByPhone(phoneNumber);

      expect(result, Right(userModel));

      verify(() => remoteDataSource.findByPhone(phoneNumber)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left(Failure) con mensaje del backend y statusCode', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/users/by-phone'),
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/users/by-phone'),
          statusCode: 404,
          data: {'message': 'Usuario no encontrado'},
        ),
        type: DioExceptionType.badResponse,
      );

      when(() => remoteDataSource.findByPhone(phoneNumber)).thenThrow(exception);

      final result = await repository.findByPhone(phoneNumber);

      expect(result, const Left(Failure(message: 'Usuario no encontrado', statusCode: 404)));

      verify(() => remoteDataSource.findByPhone(phoneNumber)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left(Failure) tomando el primer mensaje cuando el backend envía una lista', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/users/by-phone'),
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/users/by-phone'),
          statusCode: 400,
          data: {
            'message': ['número inválido', 'otro error'],
          },
        ),
        type: DioExceptionType.badResponse,
      );

      when(() => remoteDataSource.findByPhone(phoneNumber)).thenThrow(exception);

      final result = await repository.findByPhone(phoneNumber);

      expect(result, const Left(Failure(message: 'número inválido', statusCode: 400)));

      verify(() => remoteDataSource.findByPhone(phoneNumber)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left(Failure) sin statusCode cuando no hay response (error de conexión)', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/users/by-phone'),
        type: DioExceptionType.connectionError,
        error: 'Connection error',
      );

      when(() => remoteDataSource.findByPhone(phoneNumber)).thenThrow(exception);

      final result = await repository.findByPhone(phoneNumber);

      result.fold((failure) {
        expect(failure.statusCode, isNull);
        expect(failure.message, isNotEmpty);
      }, (_) => fail('Se esperaba un Left'));

      verify(() => remoteDataSource.findByPhone(phoneNumber)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left(Failure) con el toString() del error cuando no es DioException', () async {
      final exception = Exception('Error inesperado');

      when(() => remoteDataSource.findByPhone(phoneNumber)).thenThrow(exception);

      final result = await repository.findByPhone(phoneNumber);

      expect(result, Left(Failure(message: exception.toString())));

      verify(() => remoteDataSource.findByPhone(phoneNumber)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe propagar el mismo phoneNumber recibido al datasource', () async {
      const otherPhoneNumber = '911111111';

      when(() => remoteDataSource.findByPhone(otherPhoneNumber)).thenAnswer((_) async => userModel);

      await repository.findByPhone(otherPhoneNumber);

      verify(() => remoteDataSource.findByPhone(otherPhoneNumber)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });
  });

  group('findCounterpartyByMovementId', () {
    test('debe devolver Right(PublicUserEntity) cuando el datasource responde correctamente', () async {
      when(() => remoteDataSource.findCounterpartyByMovementId(movementId)).thenAnswer((_) async => userModel);

      final result = await repository.findCounterpartyByMovementId(movementId);

      expect(result, Right(userModel));

      verify(() => remoteDataSource.findCounterpartyByMovementId(movementId)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });

    test('debe devolver Left(Failure) con statusCode 404 cuando no existe el movimiento/contraparte', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/movements/$movementId/counterparty'),
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/movements/$movementId/counterparty'),
          statusCode: 404,
          data: {'message': 'Movimiento no encontrado'},
        ),
        type: DioExceptionType.badResponse,
      );

      when(() => remoteDataSource.findCounterpartyByMovementId(movementId)).thenThrow(exception);

      final result = await repository.findCounterpartyByMovementId(movementId);

      expect(result, const Left(Failure(message: 'Movimiento no encontrado', statusCode: 404)));

      verify(() => remoteDataSource.findCounterpartyByMovementId(movementId)).called(1);

      verifyNoMoreInteractions(remoteDataSource);
    });
  });
}
