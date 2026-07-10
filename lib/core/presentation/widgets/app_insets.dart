import 'package:flutter/material.dart';

import 'package:ligo_wallet_app/core/theme/app_spacing.dart';

abstract final class AppInsets {
  /// Default padding for bottom navigation bars.
  /// Left: 20 px, Top: 8 px, Right: 20 px, Bottom: 16 px
  static const bottomNavigation = EdgeInsets.fromLTRB(
    AppSpacing.xl,
    AppSpacing.sm,
    AppSpacing.xl,
    AppSpacing.lg,
  );

  /// Default page padding.
  /// Left: 20 px, Top: 16 px, Right: 20 px, Bottom: 8 px
  static const page = EdgeInsets.fromLTRB(
    AppSpacing.xl,
    AppSpacing.lg,
    AppSpacing.xl,
    AppSpacing.sm,
  );

  /// Default padding for cards.
  /// Horizontal: 16 px, Vertical: 12 px
  static const card = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );
}
