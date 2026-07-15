import 'package:ligo_wallet_app/core/di/injection_container.dart';

Future<void> resetTestDependencies() async {
  await sl.reset();
}
