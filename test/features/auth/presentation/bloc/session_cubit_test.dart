import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/session/session_manager.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';

class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class MockSessionManager extends Mock implements SessionManager {}

class MockUserEntity extends Mock implements UserEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late GetCurrentUserUseCase getCurrentUserUseCase;
  late LogoutUseCase logoutUseCase;
  late SessionManager sessionManager;
  late StreamController<void> sessionExpiredController;

  late UserEntity user;
  late Failure failure;

  setUp(() {
    getCurrentUserUseCase = MockGetCurrentUserUseCase();
    logoutUseCase = MockLogoutUseCase();
    sessionManager = MockSessionManager();

    sessionExpiredController = StreamController<void>.broadcast();

    user = MockUserEntity();
    failure = MockFailure();

    when(() => sessionManager.sessionExpired).thenAnswer((_) => sessionExpiredController.stream);

    when(() => sessionManager.reset()).thenReturn(null);
  });

  tearDown(() async {
    await sessionExpiredController.close();
  });

  SessionCubit buildCubit() {
    return SessionCubit(
      getCurrentUserUseCase: getCurrentUserUseCase,
      logoutUseCase: logoutUseCase,
      sessionManager: sessionManager,
    );
  }

  group('SessionCubit', () {
    test('debe iniciar con SessionInitial', () async {
      final cubit = buildCubit();

      expect(cubit.state, const SessionInitial());

      await cubit.close();
    });

    blocTest<SessionCubit, SessionState>(
      'debe emitir loading y authenticated cuando la sesión es válida',
      build: () {
        when(() => getCurrentUserUseCase(const NoParams())).thenAnswer((_) async => Right<Failure, UserEntity>(user));

        return buildCubit();
      },
      act: (cubit) => cubit.checkSession(),
      expect: () => [const SessionLoading(), SessionAuthenticated(user)],
      verify: (_) {
        verify(() => getCurrentUserUseCase(const NoParams())).called(1);
        verify(() => sessionManager.sessionExpired).called(1);
        verify(() => sessionManager.reset()).called(1);

        verifyNoMoreInteractions(getCurrentUserUseCase);
        verifyNoMoreInteractions(sessionManager);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'debe emitir loading y unauthenticated cuando el check inicial falla',
      build: () {
        when(() => getCurrentUserUseCase(const NoParams())).thenAnswer((_) async => Left<Failure, UserEntity>(failure));

        return buildCubit();
      },
      act: (cubit) => cubit.checkSession(),
      expect: () => [const SessionLoading(), const SessionUnauthenticated()],
      verify: (_) {
        verify(() => getCurrentUserUseCase(const NoParams())).called(1);

        verifyNever(() => sessionManager.reset());
      },
    );

    blocTest<SessionCubit, SessionState>(
      'debe emitir unauthenticated si la sesión expira antes de completar el check inicial',
      build: buildCubit,
      act: (_) async {
        sessionExpiredController.add(null);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [const SessionUnauthenticated()],
      verify: (_) {
        verifyNever(() => sessionManager.reset());
      },
    );

    blocTest<SessionCubit, SessionState>(
      'debe emitir expired si la sesión expira después de un check exitoso',
      build: () {
        when(() => getCurrentUserUseCase(const NoParams())).thenAnswer((_) async => Right<Failure, UserEntity>(user));

        return buildCubit();
      },
      act: (cubit) async {
        await cubit.checkSession();

        sessionExpiredController.add(null);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [const SessionLoading(), SessionAuthenticated(user), const SessionExpired()],
    );

    blocTest<SessionCubit, SessionState>(
      'debe emitir expired si la sesión expira después de un check fallido',
      build: () {
        when(() => getCurrentUserUseCase(const NoParams())).thenAnswer((_) async => Left<Failure, UserEntity>(failure));

        return buildCubit();
      },
      act: (cubit) async {
        await cubit.checkSession();

        sessionExpiredController.add(null);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [const SessionLoading(), const SessionUnauthenticated(), const SessionExpired()],
    );

    blocTest<SessionCubit, SessionState>(
      'debe autenticar manualmente y resetear el session manager',
      build: buildCubit,
      act: (cubit) => cubit.setAuthenticated(user),
      expect: () => [SessionAuthenticated(user)],
      verify: (_) {
        verify(() => sessionManager.reset()).called(1);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'debe emitir loading y unauthenticated al cerrar sesión',
      build: () {
        when(() => logoutUseCase(const NoParams())).thenAnswer((_) async => const Right<Failure, void>(null));

        return buildCubit();
      },
      act: (cubit) => cubit.logout(),
      expect: () => [const SessionLoading(), const SessionUnauthenticated()],
      verify: (_) {
        verify(() => logoutUseCase(const NoParams())).called(1);

        verifyNoMoreInteractions(logoutUseCase);
      },
    );
  });
}
