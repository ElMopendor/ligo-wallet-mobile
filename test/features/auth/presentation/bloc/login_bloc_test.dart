import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/login/login_bloc.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockUserEntity extends Mock implements UserEntity {}

class MockFailure extends Mock implements Failure {}

void main() {
  late LoginUseCase loginUseCase;
  late UserEntity user;
  late Failure failure;

  setUpAll(() {
    registerFallbackValue(const LoginParams(identifier: '', password: ''));
  });

  setUp(() {
    loginUseCase = MockLoginUseCase();
    user = MockUserEntity();
    failure = MockFailure();
  });

  LoginBloc buildBloc() {
    return LoginBloc(loginUseCase: loginUseCase);
  }

  group('LoginBloc', () {
    test('debe iniciar con LoginState por defecto', () {
      final bloc = buildBloc();

      expect(bloc.state, const LoginState());

      bloc.close();
    });

    blocTest<LoginBloc, LoginState>(
      'debe actualizar el identifier y volver el status a initial',
      build: buildBloc,
      seed: () => const LoginState(identifier: 'old@ligo.com', status: LoginStatus.failure),
      act: (bloc) {
        bloc.add(const LoginIdentifierChanged('new@ligo.com'));
      },
      expect: () => [const LoginState(identifier: 'new@ligo.com', status: LoginStatus.initial)],
      verify: (_) {
        verifyZeroInteractions(loginUseCase);
      },
    );

    blocTest<LoginBloc, LoginState>(
      'debe actualizar el password y volver el status a initial',
      build: buildBloc,
      seed: () => const LoginState(password: 'OldPassword', status: LoginStatus.failure),
      act: (bloc) {
        bloc.add(const LoginPasswordChanged('NewPassword123'));
      },
      expect: () => [const LoginState(password: 'NewPassword123', status: LoginStatus.initial)],
      verify: (_) {
        verifyZeroInteractions(loginUseCase);
      },
    );

    blocTest<LoginBloc, LoginState>(
      'debe ocultar o mostrar la contraseña',
      build: buildBloc,
      act: (bloc) {
        bloc.add(const LoginPasswordVisibilityToggled());
      },
      expect: () => [const LoginState(obscurePassword: false)],
      verify: (_) {
        verifyZeroInteractions(loginUseCase);
      },
    );

    blocTest<LoginBloc, LoginState>(
      'debe emitir loading y success cuando el login es exitoso',
      build: () {
        when(
          () => loginUseCase(const LoginParams(identifier: 'demo@ligo.com', password: 'Password123')),
        ).thenAnswer((_) async => Right<Failure, UserEntity>(user));

        return buildBloc();
      },
      seed: () => const LoginState(identifier: 'demo@ligo.com', password: 'Password123'),
      act: (bloc) {
        bloc.add(const LoginSubmitted());
      },
      expect: () => [
        const LoginState(identifier: 'demo@ligo.com', password: 'Password123', status: LoginStatus.loading),
        LoginState(identifier: 'demo@ligo.com', password: 'Password123', status: LoginStatus.success, user: user),
      ],
      verify: (_) {
        verify(() => loginUseCase(const LoginParams(identifier: 'demo@ligo.com', password: 'Password123'))).called(1);

        verifyNoMoreInteractions(loginUseCase);
      },
    );

    blocTest<LoginBloc, LoginState>(
      'debe emitir loading y failure cuando el login falla',
      build: () {
        when(
          () => loginUseCase(const LoginParams(identifier: 'demo@ligo.com', password: 'Password123')),
        ).thenAnswer((_) async => Left<Failure, UserEntity>(failure));

        return buildBloc();
      },
      seed: () => const LoginState(identifier: 'demo@ligo.com', password: 'Password123'),
      act: (bloc) {
        bloc.add(const LoginSubmitted());
      },
      expect: () => [
        const LoginState(identifier: 'demo@ligo.com', password: 'Password123', status: LoginStatus.loading),
        LoginState(identifier: 'demo@ligo.com', password: 'Password123', status: LoginStatus.failure, failure: failure),
      ],
      verify: (_) {
        verify(() => loginUseCase(const LoginParams(identifier: 'demo@ligo.com', password: 'Password123'))).called(1);

        verifyNoMoreInteractions(loginUseCase);
      },
    );

    blocTest<LoginBloc, LoginState>(
      'debe eliminar espacios del identifier antes de ejecutar el login',
      build: () {
        when(
          () => loginUseCase(const LoginParams(identifier: 'demo@ligo.com', password: 'Password123')),
        ).thenAnswer((_) async => Right<Failure, UserEntity>(user));

        return buildBloc();
      },
      seed: () => const LoginState(identifier: '  demo@ligo.com  ', password: 'Password123'),
      act: (bloc) {
        bloc.add(const LoginSubmitted());
      },
      verify: (_) {
        verify(() => loginUseCase(const LoginParams(identifier: 'demo@ligo.com', password: 'Password123'))).called(1);
      },
    );
  });
}
