import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ligo_wallet_app/features/movements/domain/enums/movement_type.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/features/movements/data/datasources/movements_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movement_model.dart';
import 'package:ligo_wallet_app/features/movements/data/models/movements_page_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late Dio dio;
  late MovementsRemoteDataSource dataSource;

  const movementJson = <String, dynamic>{
    'id': 'movement-1',
    'description': 'Transferencia',
    'amount': '150.50',
    'type': 'OUTCOME',
    'status': 'COMPLETED',
    'category': 'TRANSFER',
    'reference': 'REF-001',
    'createdAt': '2026-07-10T10:30:00.000Z',
  };

  setUp(() {
    dio = MockDio();
    dataSource = MovementsRemoteDataSourceImpl(dio);
  });

  group('getMovements', () {
    test('debe llamar GET /movements ', () async {
      const responseJson = <String, dynamic>{
        'items': [movementJson],
        'meta': {'page': 2, 'limit': 10, 'total': 1, 'totalPages': 1},
      };

      when(
        () => dio.get<Map<String, dynamic>>(
          '/movements',
          queryParameters: {'search': 'Luis', 'type': 'INCOME', 'status': 'COMPLETED', 'page': 2, 'limit': 10},
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/movements'),
          statusCode: 200,
          data: responseJson,
        ),
      );

      final result = await dataSource.getMovements(
        search: 'Luis',
        type: 'INCOME',
        status: 'COMPLETED',
        page: 2,
        limit: 10,
      );

      expect(result, isA<MovementsPageModel>());

      verify(
        () => dio.get<Map<String, dynamic>>(
          '/movements',
          queryParameters: {'search': 'Luis', 'type': 'INCOME', 'status': 'COMPLETED', 'page': 2, 'limit': 10},
        ),
      ).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe omitir search, type y status cuando están vacíos', () async {
      const responseJson = <String, dynamic>{
        'items': <Map<String, dynamic>>[],
        'meta': {'page': 1, 'limit': 20, 'total': 0, 'totalPages': 0},
      };

      when(() => dio.get<Map<String, dynamic>>('/movements', queryParameters: {'page': 1, 'limit': 20})).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/movements'),
          statusCode: 200,
          data: responseJson,
        ),
      );

      await dataSource.getMovements(search: '   ', type: '', status: '');

      verify(() => dio.get<Map<String, dynamic>>('/movements', queryParameters: {'page': 1, 'limit': 20})).called(1);

      verifyNoMoreInteractions(dio);
    });
  });

  group('getMovementDetail', () {
    test('debe llamar GET /movements/:id y devolver MovementModel', () async {
      when(() => dio.get<Map<String, dynamic>>('/movements/movement-1')).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/movements/movement-1'),
          statusCode: 200,
          data: movementJson,
        ),
      );

      final result = await dataSource.getMovementDetail('movement-1');

      expect(result, isA<MovementModel>());
      expect(result.id, 'movement-1');
      expect(result.amount, 150.50);
      expect(result.type, MovementType.outcome);
      expect(result.reference, 'REF-001');

      verify(() => dio.get<Map<String, dynamic>>('/movements/movement-1')).called(1);

      verifyNoMoreInteractions(dio);
    });
  });

  group('transferMoney', () {
    test('debe enviar la transferencia y devolver el movimiento creado', () async {
      const responseJson = <String, dynamic>{'movement': movementJson};

      when(
        () => dio.post<Map<String, dynamic>>(
          '/movements/transfer',
          data: {'receiverUserId': 'receiver-1', 'amount': '150.50', 'description': 'Transferencia'},
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/movements/transfer'),
          statusCode: 201,
          data: responseJson,
        ),
      );

      final result = await dataSource.transferMoney(receiverUserId: 'receiver-1', amount: 150.5);

      expect(result, isA<MovementModel>());
      expect(result.id, 'movement-1');
      expect(result.amount, 150.50);

      verify(
        () => dio.post<Map<String, dynamic>>(
          '/movements/transfer',
          data: {'receiverUserId': 'receiver-1', 'amount': '150.50', 'description': 'Transferencia'},
        ),
      ).called(1);

      verifyNoMoreInteractions(dio);
    });

    test('debe completar el monto con dos decimales', () async {
      when(
        () => dio.post<Map<String, dynamic>>(
          '/movements/transfer',
          data: {'receiverUserId': 'receiver-1', 'amount': '100.00', 'description': 'Transferencia'},
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/movements/transfer'),
          statusCode: 201,
          data: const {'movement': movementJson},
        ),
      );

      await dataSource.transferMoney(receiverUserId: 'receiver-1', amount: 100);

      verify(
        () => dio.post<Map<String, dynamic>>(
          '/movements/transfer',
          data: {'receiverUserId': 'receiver-1', 'amount': '100.00', 'description': 'Transferencia'},
        ),
      ).called(1);
    });
  });

  group('errores', () {
    test('debe propagar DioException cuando getMovements falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/movements'),
        type: DioExceptionType.connectionError,
      );

      when(
        () => dio.get<Map<String, dynamic>>('/movements', queryParameters: {'page': 1, 'limit': 20}),
      ).thenThrow(exception);

      expect(dataSource.getMovements, throwsA(same(exception)));
    });

    test('debe propagar DioException cuando getMovementDetail falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/movements/movement-1'),
        type: DioExceptionType.badResponse,
      );

      when(() => dio.get<Map<String, dynamic>>('/movements/movement-1')).thenThrow(exception);

      expect(() => dataSource.getMovementDetail('movement-1'), throwsA(same(exception)));
    });

    test('debe propagar DioException cuando transferMoney falla', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/movements/transfer'),
        type: DioExceptionType.badResponse,
      );

      when(
        () => dio.post<Map<String, dynamic>>(
          '/movements/transfer',
          data: {'receiverUserId': 'receiver-1', 'amount': '150.50', 'description': 'Transferencia'},
        ),
      ).thenThrow(exception);

      expect(() => dataSource.transferMoney(receiverUserId: 'receiver-1', amount: 150.5), throwsA(same(exception)));
    });
  });
}
