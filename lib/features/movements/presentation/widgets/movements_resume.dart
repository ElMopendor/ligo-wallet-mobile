import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_placeholder.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_flow_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_return_target.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movements_bloc.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/movement_card.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/skeletons/movement_card_skeleton.dart';

class MovementsResume extends StatelessWidget {
  const MovementsResume({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MovementsResumeHeader(),
        AppGap.md,
        _MovementsResumeContent(),
      ],
    );
  }
}

class _MovementsResumeHeader extends StatelessWidget {
  const _MovementsResumeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text('Mis movimientos', style: context.textTheme.titleLarge),
        ),
        TextButton(
          onPressed: () {
            context.push(AppRoutes.movementsHistory);
          },
          child: const Text('Ver todo'),
        ),
      ],
    );
  }
}

class _MovementsResumeContent extends StatelessWidget {
  const _MovementsResumeContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovementsBloc, MovementsState>(
      builder: (context, state) {
        return switch (state) {
          MovementsLoading() => const _MovementsResumeSkeleton(),
          MovementsFailure(:final failure) => AppPlaceholder(
            message: failure.message,
          ),
          MovementsSuccess(:final items) =>
            items.isEmpty
                ? const AppPlaceholder(message: 'No se encontraron movimientos')
                : _RecentMovementsList(
                    movements: items.take(3).toList(growable: false),
                  ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}

class _RecentMovementsList extends StatelessWidget {
  const _RecentMovementsList({required this.movements});

  final List<MovementEntity> movements;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final movement in movements)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: MovementCard(
              movement: movement,
              onTap: () {
                context.read<MovementFlowCubit>().setReturnTarget(
                  MovementReturnTarget.movements,
                );
                context.push(AppRoutes.movementDetailPath(movement.id));
              },
            ),
          ),
      ],
    );
  }
}

class _MovementsResumeSkeleton extends StatelessWidget {
  const _MovementsResumeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        MovementCardSkeleton(),
        AppGap.md,
        MovementCardSkeleton(),
        AppGap.md,
        MovementCardSkeleton(),
      ],
    );
  }
}
