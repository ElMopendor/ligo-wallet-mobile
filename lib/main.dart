import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/app_events/movement_updates_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/connectivity/connectivity_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_connectivity_gate.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/storage/secure_storage_service.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_flow_cubit.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/session/session_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initDependencies();
  await sl<SecureStorageService>().clearTokens();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(LigoWalletApp());
}

class LigoWalletApp extends StatelessWidget {
  LigoWalletApp({super.key});
  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ConnectivityCubit>()..checkConnection()),
        BlocProvider.value(value: sl<SessionCubit>()..checkSession()),
        BlocProvider.value(value: sl<MovementUpdatesCubit>()),
        BlocProvider.value(value: sl<MovementFlowCubit>()),
      ],
      child: BlocListener<SessionCubit, SessionState>(
        listener: (context, state) {
          if (state is SessionExpired) {
            appRouter.go(AppRoutes.login);

            scaffoldMessengerKey.currentState
              ?..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Tu sesión expiró. Inicia sesión nuevamente.')));
          }
          if (state is SessionUnauthenticated) {
            appRouter.go(AppRoutes.login);
          }

          if (state is SessionAuthenticated) {
            appRouter.go(AppRoutes.movements);
          }
        },
        child: MaterialApp.router(
          scaffoldMessengerKey: scaffoldMessengerKey,
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: appRouter,
          builder: (_, child) {
            return AppConnectivityGate(child: child ?? const SizedBox.shrink());
          },
        ),
      ),
    );
  }
}
