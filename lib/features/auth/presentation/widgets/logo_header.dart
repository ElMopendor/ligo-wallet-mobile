import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';

class LogoHeader extends StatelessWidget {
  const LogoHeader({super.key});

  static const heroTag = 'ligo-logo';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Hero(
          tag: heroTag,
          transitionOnUserGestures: true,
          child: SvgPicture.asset('assets/images/logo_complete.svg', width: 86, height: 86),
        ),
        AppGap.xxl,
        Text(
          'Gestiona tus movimientos de forma simple y segura.',
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
