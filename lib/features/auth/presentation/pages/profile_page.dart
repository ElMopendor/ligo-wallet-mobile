import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_placeholder.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';
import 'package:ligo_wallet_app/features/auth/presentation/utils/user_role_label.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.read<SessionCubit>().state;

    if (state is! SessionAuthenticated) {
      return const Scaffold(body: AppPlaceholder(message: 'No hay sesión activa.'));
    }

    final user = state.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: SafeArea(
        child: Padding(
          padding: AppInsets.page,
          child: Column(
            children: [
              CircleAvatar(
                radius: AppSpacing.xxxl + AppSpacing.sm,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                foregroundColor: AppColors.primary,
                child: Text(user.name[0].toUpperCase(), style: context.textTheme.displayMedium),
              ),
              AppGap.lg,
              Text(user.name, textAlign: TextAlign.center, style: context.textTheme.headlineMedium),
              AppGap.xs,
              Text(user.email, style: context.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
              AppGap.xxl,
              Card(
                child: Padding(
                  padding: AppInsets.card,
                  child: Column(
                    children: [
                      _ProfileRow('Nombre', user.name),
                      const Divider(height: AppSpacing.xxl),
                      _ProfileRow('Correo', user.email),
                      const Divider(height: AppSpacing.xxl),
                      _ProfileRow('Rol', user.role.label),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              AppButton(
                label: 'Cerrar sesión',
                icon: Icons.logout_rounded,
                variant: AppButtonVariant.danger,
                expand: true,
                onPressed: context.read<SessionCubit>().logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(flex: 2, child: Text(label, style: context.textTheme.bodySmall)),
        AppGap.hLg,
        Expanded(
          flex: 3,
          child: Text(value, textAlign: TextAlign.right, style: context.textTheme.titleSmall),
        ),
      ],
    );
  }
}
