import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/register/register_bloc.dart';

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockFailure extends Mock implements Failure {}

void main() {
  late RegisterUseCase registerUseCase;
  late Failure failure;

  const validParams = RegisterParams(
    name: 'Luis Rojas',
    email: 'luis@ligo.com',
    phoneNumber: '999999999',
    password: 'Password123',
  );

  setUp(() {
    registerUseCase = MockRegisterUseCase();
    failure = MockFailure();
  });

  RegisterBloc buildBloc() {
    return RegisterBloc(registerUseCase: registerUseCase);
  }

  group('RegisterBloc', () {
    test('debe iniciar con RegisterState por defecto', () async {
      final bloc = buildBloc();

      expect(bloc.state, const RegisterState());

      await bloc.close();
    });

    blocTest<RegisterBloc, RegisterState>(
      'debe actualizar el nombre y volver el status a initial',
      build: buildBloc,
      seed: () =>
          const RegisterState(name: 'Nombre anterior', status: RegisterStatus.failure, errorMessage: 'Error anterior'),
      act: (bloc) {
        bloc.add(const RegisterNameChanged('Luis Rojas'));
      },
      expect: () => [const RegisterState(name: 'Luis Rojas', status: RegisterStatus.initial)],
      verify: (_) {
        verifyZeroInteractions(registerUseCase);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'debe actualizar el correo y volver el status a initial',
      build: buildBloc,
      seed: () => const RegisterState(email: 'old@ligo.com', status: RegisterStatus.failure),
      act: (bloc) {
        bloc.add(const RegisterEmailChanged('new@ligo.com'));
      },
      expect: () => [const RegisterState(email: 'new@ligo.com', status: RegisterStatus.initial)],
      verify: (_) {
        verifyZeroInteractions(registerUseCase);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'debe actualizar el teléfono y volver el status a initial',
      build: buildBloc,
      seed: () => const RegisterState(phoneNumber: '988888888', status: RegisterStatus.failure),
      act: (bloc) {
        bloc.add(const RegisterPhoneChanged('999999999'));
      },
      expect: () => [const RegisterState(phoneNumber: '999999999', status: RegisterStatus.initial)],
      verify: (_) {
        verifyZeroInteractions(registerUseCase);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'debe actualizar la contraseña y volver el status a initial',
      build: buildBloc,
      seed: () => const RegisterState(password: 'OldPassword', status: RegisterStatus.failure),
      act: (bloc) {
        bloc.add(const RegisterPasswordChanged('Password123'));
      },
      expect: () => [const RegisterState(password: 'Password123', status: RegisterStatus.initial)],
      verify: (_) {
        verifyZeroInteractions(registerUseCase);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'debe alternar la visibilidad de la contraseña',
      build: buildBloc,
      act: (bloc) {
        bloc.add(const RegisterPasswordVisibilityToggled());
      },
      expect: () => [const RegisterState(obscurePassword: false)],
      verify: (_) {
        verifyZeroInteractions(registerUseCase);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'debe emitir loading y success cuando el registro funciona',
      build: () {
        when(() => registerUseCase(validParams)).thenAnswer((_) async => const Right<Failure, Unit>(unit));

        return buildBloc();
      },
      seed: () => const RegisterState(
        name: 'Luis Rojas',
        email: 'luis@ligo.com',
        phoneNumber: '999999999',
        password: 'Password123',
      ),
      act: (bloc) {
        bloc.add(const RegisterSubmitted());
      },
      expect: () => [
        const RegisterState(
          name: 'Luis Rojas',
          email: 'luis@ligo.com',
          phoneNumber: '999999999',
          password: 'Password123',
          status: RegisterStatus.loading,
        ),
        const RegisterState(
          name: 'Luis Rojas',
          email: 'luis@ligo.com',
          phoneNumber: '999999999',
          password: 'Password123',
          status: RegisterStatus.success,
        ),
      ],
      verify: (_) {
        verify(() => registerUseCase(validParams)).called(1);

        verifyNoMoreInteractions(registerUseCase);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'debe emitir loading y failure cuando el registro falla',
      build: () {
        when(() => failure.message).thenReturn('No se pudo registrar');

        when(() => registerUseCase(validParams)).thenAnswer((_) async => Left<Failure, Unit>(failure));

        return buildBloc();
      },
      seed: () => const RegisterState(
        name: 'Luis Rojas',
        email: 'luis@ligo.com',
        phoneNumber: '999999999',
        password: 'Password123',
      ),
      act: (bloc) {
        bloc.add(const RegisterSubmitted());
      },
      expect: () => [
        const RegisterState(
          name: 'Luis Rojas',
          email: 'luis@ligo.com',
          phoneNumber: '999999999',
          password: 'Password123',
          status: RegisterStatus.loading,
        ),
        const RegisterState(
          name: 'Luis Rojas',
          email: 'luis@ligo.com',
          phoneNumber: '999999999',
          password: 'Password123',
          status: RegisterStatus.failure,
          errorMessage: 'No se pudo registrar',
        ),
      ],
      verify: (_) {
        verify(() => registerUseCase(validParams)).called(1);

        verifyNoMoreInteractions(registerUseCase);
      },
    );

    blocTest<RegisterBloc, RegisterState>(
      'debe recortar nombre, correo y teléfono antes de registrar',
      build: () {
        when(
          () => registerUseCase(
            const RegisterParams(
              name: 'Luis Rojas',
              email: 'luis@ligo.com',
              phoneNumber: '999999999',
              password: ' Password123 ',
            ),
          ),
        ).thenAnswer((_) async => const Right<Failure, Unit>(unit));

        return buildBloc();
      },
      seed: () => const RegisterState(
        name: '  Luis Rojas  ',
        email: '  luis@ligo.com  ',
        phoneNumber: '  999999999  ',
        password: ' Password123 ',
      ),
      act: (bloc) {
        bloc.add(const RegisterSubmitted());
      },
      verify: (_) {
        verify(
          () => registerUseCase(
            const RegisterParams(
              name: 'Luis Rojas',
              email: 'luis@ligo.com',
              phoneNumber: '999999999',
              password: ' Password123 ',
            ),
          ),
        ).called(1);

        verifyNoMoreInteractions(registerUseCase);
      },
    );
  });
}
