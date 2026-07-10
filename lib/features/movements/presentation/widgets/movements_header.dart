import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';

class MovementsHeader extends StatelessWidget {
  const MovementsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select<SessionCubit, String>((cubit) {
      final state = cubit.state;

      if (state is SessionAuthenticated) {
        return state.user.name;
      }

      return 'Usuario';
    });

    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola,',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              AppGap.xs,
              Text(name, style: context.textTheme.headlineLarge),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => context.push(AppRoutes.profile),
          child: CircleAvatar(
            radius: AppSpacing.xxl,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            foregroundColor: AppColors.primary,
            child: Text(initial, style: context.textTheme.titleMedium),
          ),
        ),
      ],
    );
  }
}
