import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/skeletons/payment_qr_skeleton.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/payment_token/payment_token_cubit.dart';

import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_placeholder.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';

class ReceiveMoneyPage extends StatelessWidget {
  const ReceiveMoneyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<PaymentTokenCubit>()..load(), child: const _ReceiveMoneyView());
  }
}

class _ReceiveMoneyView extends StatelessWidget {
  const _ReceiveMoneyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recibir')),
      body: SafeArea(
        child: Padding(
          padding: AppInsets.page,
          child: BlocBuilder<PaymentTokenCubit, PaymentTokenState>(
            builder: (context, state) {
              if (state is PaymentTokenLoading) {
                return const PaymentQrSkeleton();
              }

              if (state is PaymentTokenFailure) {
                return AppPlaceholder(
                  message: state.message,
                  action: AppButton(
                    label: 'Reintentar',
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.outlined,
                    onPressed: () {
                      context.read<PaymentTokenCubit>().load();
                    },
                  ),
                );
              }

              if (state is PaymentTokenSuccess) {
                final paymentToken = state.paymentToken;
                final receiver = paymentToken.receiver;

                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: AppInsets.card,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: QrImageView(
                          data: paymentToken.token,
                          version: QrVersions.auto,
                          size: 240,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      AppGap.xxl,
                      Text(
                        receiver.name,
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      AppGap.sm,
                      Text(
                        receiver.phoneNumber,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AppGap.lg,
                      Text(
                        'Muéstrale este QR a quien quiera transferirte dinero.',
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                      ),
                      AppGap.xxl,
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
                    ],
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
