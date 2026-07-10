import 'package:flutter/material.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';

class NoConnectionOverlay extends StatelessWidget {
  const NoConnectionOverlay({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: SafeArea(
        child: Padding(
          padding: AppInsets.page,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 72, color: AppColors.primary),
                AppGap.xxl,
                Text('Sin conexión a Internet', textAlign: TextAlign.center, style: context.textTheme.headlineMedium),
                AppGap.md,
                Text(
                  'Verifica tu conexión a Internet e inténtalo nuevamente.',
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium,
                ),
                AppGap.xxl,
                AppButton(label: 'Reintentar', icon: Icons.refresh_rounded, onPressed: onRetry),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
