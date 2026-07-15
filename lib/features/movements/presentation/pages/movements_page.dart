import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/app_events/movement_updates_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_double_back_to_exit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_flow_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_return_target.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/account/account_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movements_bloc.dart';
import 'package:ligo_wallet_app/features/movements/presentation/pages/movements_page_keys.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/balance_card.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/movements_header.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/movements_resume.dart';

class MovementsPage extends StatelessWidget {
  const MovementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MovementsBloc>()..add(const RecentMovementsRequested())),
        BlocProvider(create: (_) => sl<AccountCubit>()..loadAccount()),
      ],
      child: const _MovementsView(),
    );
  }
}

class _MovementsView extends StatelessWidget {
  const _MovementsView();

  @override
  Widget build(BuildContext context) {
    return DoubleBackToExit(
      onExit: () async {
        await context.read<SessionCubit>().logout();
        SystemNavigator.pop();
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<MovementUpdatesCubit, int>(
            listener: (context, _) {
              context.read<AccountCubit>().loadAccount();
              context.read<MovementsBloc>().add(const RecentMovementsRequested());
            },
          ),

          BlocListener<AccountCubit, AccountState>(
            listenWhen: (previous, current) {
              return previous.status != current.status && current.status == AccountStatus.failure;
            },
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.message ?? 'No pudimos cargar el saldo.'),
                    backgroundColor: AppColors.error,
                  ),
                );
            },
          ),
        ],
        child: Scaffold(
          key: MovementsPageKeys.page,
          bottomNavigationBar: SafeArea(
            minimum: AppInsets.bottomNavigation,
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Recibir',
                    icon: Icons.qr_code_2_rounded,
                    variant: AppButtonVariant.outlined,
                    onPressed: () => context.push(AppRoutes.receiveMoney),
                  ),
                ),
                AppGap.hMd,
                Expanded(
                  child: AppButton(
                    label: 'Transferir',
                    icon: Icons.send_rounded,
                    onPressed: () {
                      context.read<MovementFlowCubit>().setReturnTarget(MovementReturnTarget.movements);
                      context.push(AppRoutes.transferMoney);
                    },
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<AccountCubit>().loadAccount();
                context.read<MovementsBloc>().add(const RecentMovementsRequested());
              },
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: AppInsets.page,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const MovementsHeader(),
                          AppGap.xxl,
                          const BalanceCard(),
                          AppGap.xxl,
                          const MovementsResume(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
