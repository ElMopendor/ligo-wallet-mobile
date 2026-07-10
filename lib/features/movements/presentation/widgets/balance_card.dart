import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_shimmer.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/core/utils/money_formatter.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/account/account_cubit.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: AppInsets.card,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_BalanceHeader(), AppGap.sm, _BalanceAmount()],
        ),
      ),
    );
  }
}

class _BalanceHeader extends StatelessWidget {
  const _BalanceHeader();

  @override
  Widget build(BuildContext context) {
    final showBalance = context.select<AccountCubit, bool>(
      (cubit) => cubit.state.showBalance,
    );

    return Row(
      children: [
        Expanded(
          child: Text(
            'Saldo disponible',
            style: context.textTheme.labelMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ),
        IconButton(
          onPressed: context.read<AccountCubit>().toggleBalance,
          icon: Icon(
            showBalance
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _BalanceAmount extends StatelessWidget {
  const _BalanceAmount();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AccountCubit>().state;

    final isLoading = state.isLoading;
    final showBalance = state.showBalance;
    final balance = state.account?.availableBalance ?? 0;
    final currency = state.account?.currency ?? 'PEN';
    final balanceText = isLoading || !showBalance
        ? 'S/ ••••••'
        : MoneyFormatter.pen(balance);

    return AppShimmer(
      enabled: isLoading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            balanceText,
            style: context.textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          AppGap.sm,
          Text(
            currency,
            style: context.textTheme.titleSmall?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
