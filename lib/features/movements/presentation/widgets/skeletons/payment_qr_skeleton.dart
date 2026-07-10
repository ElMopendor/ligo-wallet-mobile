import 'package:flutter/material.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_shimmer.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_skeleton_box.dart';

class PaymentQrSkeleton extends StatelessWidget {
  const PaymentQrSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      enabled: true,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppSkeletonBox(width: 276, height: 276, borderRadius: 28),
            AppGap.lg,
            const AppSkeletonBox(width: 180, height: 24),
            AppGap.md,
            const AppSkeletonBox(width: 120, height: 16),
            AppGap.md,
            const AppSkeletonBox(width: 240, height: 14),
            AppGap.lg,
            const AppSkeletonBox(
              width: double.infinity,
              height: 48,
              borderRadius: 14,
            ),
          ],
        ),
      ),
    );
  }
}
