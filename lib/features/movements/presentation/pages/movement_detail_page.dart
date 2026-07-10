import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/utils/money_formatter.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/detail/movement_detail_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_flow_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_return_target.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/transfer/transfer_intent/transfer_intent_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_placeholder.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';
import 'package:ligo_wallet_app/features/movements/presentation/utils/movement_status_label.dart';
import 'package:ligo_wallet_app/features/movements/presentation/utils/movement_type_label.dart';

class MovementDetailPage extends StatelessWidget {
  const MovementDetailPage({super.key, this.movementId, this.movement})
    : assert(movementId != null || movement != null, 'movementId or movement is required');

  final String? movementId;
  final MovementEntity? movement;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MovementDetailCubit>()..load(movementId, movement)),
        BlocProvider(create: (_) => sl<TransferIntentCubit>()),
      ],
      child: const _MovementDetailView(),
    );
  }
}

class _MovementDetailView extends StatelessWidget {
  const _MovementDetailView();

  void _onBack(BuildContext context) {
    switch (context.read<MovementFlowCubit>().state) {
      case MovementReturnTarget.movements:
        context.go(AppRoutes.movements);
        break;

      case MovementReturnTarget.history:
        context.go(AppRoutes.movementsHistory);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,

      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        _onBack(context);
      },
      child: BlocListener<TransferIntentCubit, TransferIntentState>(
        listener: (context, state) {
          if (state is TransferIntentFailure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }

          if (state is TransferIntentSuccess) {
            context.push(AppRoutes.transferIntent, extra: state.receiver);
          }
        },
        child: Scaffold(
          body: BlocBuilder<MovementDetailCubit, MovementDetailState>(
            builder: (context, state) {
              if (state is MovementDetailLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is MovementDetailFailure) {
                return AppPlaceholder(message: state.failure.message);
              }

              if (state is MovementDetailSuccess) {
                final movement = state.movement;
                final color = movement.isIncome ? AppColors.income : AppColors.outcome;

                return SafeArea(
                  child: Padding(
                    padding: AppInsets.page,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(onPressed: () => _onBack(context), icon: const Icon(Icons.arrow_back)),
                            Expanded(
                              child: Text(
                                'Detalle del movimiento',
                                textAlign: TextAlign.center,
                                style: context.textTheme.titleLarge,
                              ),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                        AppGap.xxxl,
                        Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(
                            movement.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                            color: color,
                            size: 38,
                          ),
                        ),
                        AppGap.xl,
                        Text(
                          MoneyFormatter.pen(movement.amount),
                          style: context.textTheme.headlineLarge?.copyWith(
                            color: color,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        AppGap.sm,
                        Text(movement.description, textAlign: TextAlign.center, style: context.textTheme.titleLarge),
                        AppGap.xxxl,
                        Card(
                          child: Padding(
                            padding: AppInsets.card,
                            child: Column(
                              children: [
                                _DetailRow('Categoría', movement.category),
                                _DetailRow('Estado', movement.status.label),
                                _DetailRow('Tipo', movement.type.label),
                                if (movement.reference != null) _DetailRow('Referencia', movement.reference!),
                                _DetailRow(
                                  'Fecha',
                                  DateFormat('dd/MM/yyyy HH:mm').format(movement.createdAt.toLocal()),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        AppButton(
                          label: 'Compartir',
                          icon: Icons.share_outlined,
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text('La funcionalidad para compartir estará disponible próximamente.'),
                                ),
                              );
                          },
                        ),
                        AppGap.md,
                        AppButton(
                          label: 'Transferir',
                          icon: Icons.send_rounded,
                          variant: AppButtonVariant.outlined,
                          onPressed: () {
                            context.read<TransferIntentCubit>().findCounterpartyByMovementId(movement.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: context.textTheme.bodySmall)),
          AppGap.hLg,
          Expanded(
            flex: 3,
            child: Text(value, textAlign: TextAlign.right, style: context.textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}
