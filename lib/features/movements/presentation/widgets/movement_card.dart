import 'package:flutter/material.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';
import 'package:ligo_wallet_app/core/utils/money_formatter.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';

class MovementCard extends StatelessWidget {
  const MovementCard({required this.movement, this.onTap, super.key});

  final MovementEntity movement;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = movement.isIncome ? AppColors.income : AppColors.outcome;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: AppInsets.card,
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.lg),
                ),
                child: Icon(
                  movement.isIncome
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: color,
                ),
              ),

              AppGap.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movement.description,
                      style: context.textTheme.titleMedium,
                    ),
                    AppGap.xs,
                    Text(movement.category, style: context.textTheme.bodySmall),
                  ],
                ),
              ),
              Text(
                MoneyFormatter.pen(movement.amount),
                style: context.textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
