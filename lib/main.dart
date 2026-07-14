import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/app_events/movement_updates_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/connectivity/connectivity_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_connectivity_gate.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/storage/secure_storage_service.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_flow_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_return_target.dart';
import 'package:ligo_wallet_app/features/notifications/domain/entities/notification_entity.dart';
import 'package:ligo_wallet_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'features/auth/presentation/bloc/session/session_cubit.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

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
        BlocProvider.value(value: sl<NotificationsCubit>()..initialize()),
        BlocProvider.value(value: sl<MovementUpdatesCubit>()),
        BlocProvider.value(value: sl<MovementFlowCubit>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<SessionCubit, SessionState>(
            listener: (context, state) {
              final notificationsCubit = context.read<NotificationsCubit>();

              switch (state) {
                case SessionExpired():
                  notificationsCubit.disableDeviceRegistration();

                  appRouter.go(AppRoutes.login);

                  scaffoldMessengerKey.currentState
                    ?..hideCurrentSnackBar()
                    ..showSnackBar(const SnackBar(content: Text('Tu sesión expiró. Inicia sesión nuevamente.')));

                case SessionUnauthenticated():
                  notificationsCubit.disableDeviceRegistration();
                  appRouter.go(AppRoutes.login);

                case SessionAuthenticated():
                  appRouter.go(AppRoutes.movements);

                  notificationsCubit.registerDevice();

                case SessionInitial():
                case SessionLoading():
                  break;
              }
            },
          ),

          BlocListener<NotificationsCubit, NotificationsState>(
            listener: (context, state) {
              switch (state) {
                case NotificationReceived():
                  _showIncomingNotification(state.notification);

                case NotificationOpened():
                  _openNotification(state.notification);

                case NotificationsFailure():
                  debugPrint('Notifications error: ${state.message}');

                case NotificationsInitial():
                case NotificationsLoading():
                case NotificationsReady():
                  break;
              }
            },
          ),
        ],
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

  void _showIncomingNotification(NotificationEntity notification) {
    scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notification.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(notification.body),
            ],
          ),
          action: notification.movement == null
              ? null
              : SnackBarAction(
                  label: 'Ver',
                  onPressed: () {
                    _openNotification(notification);
                  },
                ),
        ),
      );

    sl<MovementUpdatesCubit>().notifyUpdated();
  }

  void _openNotification(NotificationEntity notification) {
    final movement = notification.movement;

    if (movement == null) return;

    sl<MovementFlowCubit>().setReturnTarget(MovementReturnTarget.movements);

    appRouter.push(AppRoutes.movementDetailPath(movement.id), extra: movement);
  }
}
