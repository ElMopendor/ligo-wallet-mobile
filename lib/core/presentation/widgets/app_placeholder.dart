import 'package:flutter/material.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';

class AppPlaceholder extends StatelessWidget {
  const AppPlaceholder({
    required this.message,
    this.icon,
    this.action,
    super.key,
  });

  final String message;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 44, color: AppColors.textSecondary),
              const SizedBox(height: 16),
            ],

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),

            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
