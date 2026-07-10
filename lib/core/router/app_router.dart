import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/presentation/pages/splash_page.dart';

import 'package:ligo_wallet_app/features/auth/presentation/pages/login_page.dart';
import 'package:ligo_wallet_app/features/auth/presentation/pages/profile_page.dart';
import 'package:ligo_wallet_app/features/auth/presentation/pages/register_page.dart';

import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/movement_detail_page.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/movements_history_page.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/movements_page.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/qr_scanner_page.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/receive_money_page.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/transfer_intent_page.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/transfer_contacts_page.dart';

import 'app_routes.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashPage()),
    GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginPage()),
    GoRoute(path: AppRoutes.register, builder: (context, state) => const RegisterPage()),
    GoRoute(path: AppRoutes.profile, builder: (context, state) => const ProfilePage()),

    GoRoute(
      path: AppRoutes.movements,
      builder: (context, state) => const MovementsPage(),
      routes: [
        GoRoute(path: AppRouteSegments.history, builder: (context, state) => const MovementsHistoryPage()),
        GoRoute(path: AppRouteSegments.receive, builder: (context, state) => const ReceiveMoneyPage()),
        GoRoute(
          path: AppRouteSegments.transfer,
          builder: (context, state) => const TransferContactsPage(),
          routes: [
            GoRoute(
              path: AppRouteSegments.intent,
              builder: (context, state) {
                final extra = state.extra;

                if (extra is! PublicUserEntity) {
                  return const TransferContactsPage();
                }

                return TransferIntentPage(receiver: extra);
              },
            ),
            GoRoute(path: AppRouteSegments.qrScanner, builder: (context, state) => const QrScannerPage()),
          ],
        ),

        // Mantener la ruta dinámica después de las rutas estáticas.
        GoRoute(
          path: AppRouteSegments.movementId,
          builder: (context, state) {
            final id = state.pathParameters['id'];
            final extra = state.extra;

            final movement = extra is MovementEntity ? extra : null;

            return MovementDetailPage(movementId: id, movement: movement);
          },
        ),
      ],
    ),
  ],
);
