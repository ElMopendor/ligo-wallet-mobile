import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/app_events/movement_updates_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/transfer/transfer_money/transfer_money_cubit.dart';

import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';

class TransferIntentPage extends StatelessWidget {
  const TransferIntentPage({required this.receiver, super.key});

  final PublicUserEntity receiver;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TransferMoneyCubit>(),
      child: _TransferIntentView(receiver: receiver),
    );
  }
}

class _TransferIntentView extends StatelessWidget {
  const _TransferIntentView({required this.receiver});

  final PublicUserEntity receiver;

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();

    context.read<TransferMoneyCubit>().transfer(receiverUserId: receiver.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransferMoneyCubit, TransferMoneyState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == TransferMoneyStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message ?? 'No pudimos realizar la transferencia.')));
        }

        if (state.status == TransferMoneyStatus.success) {
          final movement = state.movement;

          if (movement == null) return;

          context.read<MovementUpdatesCubit>().notifyUpdated();

          context.replace(AppRoutes.movementDetailPath(movement.id), extra: movement);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Transferir')),
        body: SafeArea(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

            slivers: [
              SliverPadding(
                padding: AppInsets.page,

                sliver: SliverFillRemaining(
                  hasScrollBody: false,

                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: AppSpacing.xxxl,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                        foregroundColor: AppColors.primary,
                        child: Text(
                          receiver.name.trim().isNotEmpty ? receiver.name.trim()[0].toUpperCase() : '?',
                          style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),

                      AppGap.md,
                      Text(
                        receiver.name,
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      AppGap.xs,
                      Text(receiver.phoneNumber, style: context.textTheme.bodySmall),
                      const Spacer(),
                      Text(
                        'Monto a transferir',
                        style: context.textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
                      ),
                      AppGap.sm,
                      TextField(
                        autofocus: true,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                        style: context.textTheme.headlineLarge?.copyWith(fontSize: 44, fontWeight: FontWeight.w900),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: '0.00',
                          prefixText: 'S/ ',
                          prefixStyle: context.textTheme.headlineLarge?.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        onChanged: context.read<TransferMoneyCubit>().amountChanged,
                        onSubmitted: (_) => _submit(context),
                      ),
                      const Spacer(),
                      BlocSelector<TransferMoneyCubit, TransferMoneyState, ({bool canContinue, bool isLoading})>(
                        selector: (state) =>
                            (canContinue: state.canContinue, isLoading: state.status == TransferMoneyStatus.loading),
                        builder: (context, viewData) {
                          return AppButton(
                            label: 'Continuar',
                            isLoading: viewData.isLoading,
                            onPressed: viewData.canContinue ? () => _submit(context) : null,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
