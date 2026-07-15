import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ligo_wallet_app/features/auth/presentation/pages/login_page.dart';
import 'package:ligo_wallet_app/features/auth/presentation/pages/login_page_keys.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/movements_page.dart';
import 'package:ligo_wallet_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('logs in successfully with valid credentials', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget, reason: 'La aplicación no inició en LoginPage');

    final identifierFinder = find.byKey(LoginPageKeys.identifierField);
    final passwordFinder = find.byKey(LoginPageKeys.passwordField);
    final submitFinder = find.byKey(LoginPageKeys.submitButton);

    expect(identifierFinder, findsOneWidget, reason: 'No se encontró el campo de usuario');
    expect(passwordFinder, findsOneWidget, reason: 'No se encontró el campo de contraseña');
    expect(submitFinder, findsOneWidget, reason: 'No se encontró el botón Ingresar');

    await tester.enterText(identifierFinder, 'lucho@ligo.com');
    await tester.enterText(passwordFinder, 'lucho123');

    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    expect(find.byType(MovementsPage), findsOneWidget);
  });
}
