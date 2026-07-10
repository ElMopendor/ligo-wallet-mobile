import 'package:flutter/widgets.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';

abstract final class AppGap {
  /// Vertical - 4 px
  static const xs = SizedBox(height: AppSpacing.xs);

  /// Vertical - 8 px
  static const sm = SizedBox(height: AppSpacing.sm);

  /// Vertical - 12 px
  static const md = SizedBox(height: AppSpacing.md);

  /// Vertical - 16 px
  static const lg = SizedBox(height: AppSpacing.lg);

  /// Vertical - 20 px
  static const xl = SizedBox(height: AppSpacing.xl);

  /// Vertical - 24 px
  static const xxl = SizedBox(height: AppSpacing.xxl);

  /// Vertical - 32 px
  static const xxxl = SizedBox(height: AppSpacing.xxxl);

  /// Horizontal - 4 px
  static const hXs = SizedBox(width: AppSpacing.xs);

  /// Horizontal - 8 px
  static const hSm = SizedBox(width: AppSpacing.sm);

  /// Horizontal - 12 px
  static const hMd = SizedBox(width: AppSpacing.md);

  /// Horizontal - 16 px
  static const hLg = SizedBox(width: AppSpacing.lg);

  /// Horizontal - 20 px
  static const hXl = SizedBox(width: AppSpacing.xl);

  /// Horizontal - 24 px
  static const hXxl = SizedBox(width: AppSpacing.xxl);
}
