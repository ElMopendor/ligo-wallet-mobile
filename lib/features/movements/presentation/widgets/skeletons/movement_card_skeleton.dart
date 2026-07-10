import 'package:flutter/material.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_shimmer.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_skeleton_box.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_skeleton_circle.dart';

class MovementCardSkeleton extends StatelessWidget {
  const MovementCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      enabled: true,
      child: Card(
        child: Padding(
          padding: AppInsets.card,
          child: Row(
            children: [
              const AppSkeletonCircle(size: 44),
              AppGap.hMd,
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeletonBox(width: double.infinity, height: 14),
                    AppGap.xs,
                    AppSkeletonBox(width: 120, height: 12),
                  ],
                ),
              ),
              AppGap.hMd,
              const AppSkeletonBox(width: 72, height: 18),
            ],
          ),
        ),
      ),
    );
  }
}
