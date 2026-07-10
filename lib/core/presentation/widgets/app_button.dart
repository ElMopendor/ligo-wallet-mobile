import 'package:flutter/material.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';

enum AppButtonVariant { elevated, outlined, danger, text }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.elevated,
    this.isLoading = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;

    final progressColor = switch (variant) {
      AppButtonVariant.elevated => Colors.white,
      AppButtonVariant.outlined => AppColors.primary,
      AppButtonVariant.danger => AppColors.error,
      AppButtonVariant.text => AppColors.primary,
    };

    final child = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: progressColor,
            ),
          )
        : icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(icon), const SizedBox(width: 8), Text(label)],
          );

    final dangerStyle = OutlinedButton.styleFrom(
      foregroundColor: AppColors.error,
      side: const BorderSide(color: AppColors.error),
    );

    Widget button = switch (variant) {
      AppButtonVariant.elevated => ElevatedButton(
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.danger => OutlinedButton(
        style: dangerStyle,
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: callback, child: child),
    };

    if (expand) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}
