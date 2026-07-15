import 'package:flutter_test/flutter_test.dart';
import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';
import 'package:ligo_wallet_app/features/auth/presentation/pages/login_page.dart';
import 'package:ligo_wallet_app/features/auth/presentation/pages/login_page_keys.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../mocks/auth_mocks.dart';

void main() {
  late MockLoginBloc loginBloc;
  late MockSessionCubit sessionCubit;

  setUp(() async {
    await sl.reset();

    loginBloc = MockLoginBloc();
    sessionCubit = MockSessionCubit();

    when(() => loginBloc.state).thenReturn(const LoginState());

    when(() => sessionCubit.state).thenReturn(const SessionInitial());

    sl.registerFactory<LoginBloc>(() => loginBloc);
  });

  tearDown(() async {
    await sl.reset(dispose: false);
  });

  group('LoginPage', () {
    testWidgets('renders the login form correctly', (tester) async {
      await tester.pumpApp(child: const LoginPage(), sessionCubit: sessionCubit);

      expect(find.text('Correo o celular'), findsOneWidget);
      expect(find.text('Contraseña'), findsOneWidget);
      expect(find.text('Ingresar'), findsOneWidget);
      expect(find.text('¿No tienes una cuenta?'), findsOneWidget);
      expect(find.text('Crear cuenta'), findsOneWidget);
    });

    testWidgets('sends identifier, password and submit events when valid credentials are entered', (tester) async {
      await tester.pumpApp(child: const LoginPage(), sessionCubit: sessionCubit);

      await tester.enterText(find.byKey(LoginPageKeys.identifierField), 'lucho@ligo.com');
      await tester.enterText(find.byKey(LoginPageKeys.passwordField), 'lucho123');

      await tester.pump();

      expect(find.text('lucho@ligo.com'), findsOneWidget);
      expect(find.text('lucho123'), findsOneWidget);

      await tester.ensureVisible(find.byKey(LoginPageKeys.submitButton));
      await tester.tap(find.byKey(LoginPageKeys.submitButton));

      await tester.pump();

      verify(() => loginBloc.add(const LoginIdentifierChanged('lucho@ligo.com'))).called(1);
      verify(() => loginBloc.add(const LoginPasswordChanged('lucho123'))).called(1);
      verify(() => loginBloc.add(const LoginSubmitted())).called(1);
    });
  });
}
