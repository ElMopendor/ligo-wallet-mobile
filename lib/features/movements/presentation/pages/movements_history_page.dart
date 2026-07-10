import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/app_events/movement_updates_cubit.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/theme/app_spacing.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_flow_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_return_target.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movements_bloc.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/movement_card.dart';

import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_placeholder.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/skeletons/movement_card_skeleton.dart';

class MovementsHistoryPage extends StatelessWidget {
  const MovementsHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MovementsBloc>()..add(const MovementsRequested()),
      child: const _MovementsHistoryView(),
    );
  }
}

class _MovementsHistoryView extends StatelessWidget {
  const _MovementsHistoryView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<MovementUpdatesCubit, int>(
      listener: (context, _) {
        context.read<MovementsBloc>().add(const MovementsRefreshed());
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Mis movimientos')),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<MovementsBloc>().add(const MovementsRefreshed());
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: AppInsets.page,
                    child: Column(
                      children: [
                        TextField(
                          decoration: const InputDecoration(
                            hintText: 'Buscar movimiento',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (value) {
                            context.read<MovementsBloc>().add(
                              MovementsSearchChanged(value),
                            );
                          },
                        ),
                        AppGap.lg,
                        const _TypeFilters(),
                      ],
                    ),
                  ),
                ),
                BlocBuilder<MovementsBloc, MovementsState>(
                  builder: (context, state) {
                    if (state is MovementsLoading) {
                      return SliverPadding(
                        padding: AppInsets.page,
                        sliver: SliverList.separated(
                          itemCount: 5,
                          separatorBuilder: (_, _) => AppGap.md,
                          itemBuilder: (_, _) => const MovementCardSkeleton(),
                        ),
                      );
                    }

                    if (state is MovementsFailure) {
                      return SliverFillRemaining(
                        child: AppPlaceholder(message: state.failure.message),
                      );
                    }

                    if (state is MovementsSuccess) {
                      debugPrint('items length: ${state.items.length}');
                      if (state.items.isEmpty) {
                        return const SliverFillRemaining(
                          child: AppPlaceholder(
                            message: 'No se encontraron movimientos.',
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: AppInsets.page,
                        sliver: SliverList.builder(
                          itemCount: state.items.length,
                          itemBuilder: (context, index) {
                            final movement = state.items[index];

                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: MovementCard(
                                movement: movement,
                                onTap: () {
                                  context
                                      .read<MovementFlowCubit>()
                                      .setReturnTarget(
                                        MovementReturnTarget.history,
                                      );
                                  context.push(
                                    AppRoutes.movementDetailPath(movement.id),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      );
                    }

                    return const SliverFillRemaining(child: SizedBox.shrink());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeFilters extends StatelessWidget {
  const _TypeFilters();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovementsBloc, MovementsState>(
      builder: (context, state) {
        final selectedType = state is MovementsSuccess
            ? state.selectedType
            : null;

        return Row(
          children: [
            _FilterChip(
              label: 'Todos',
              selected: selectedType == null,
              onTap: () {
                context.read<MovementsBloc>().add(
                  const MovementsTypeChanged(null),
                );
              },
            ),
            AppGap.hSm,
            _FilterChip(
              label: 'Ingresos',
              selected: selectedType == 'INCOME',
              onTap: () {
                context.read<MovementsBloc>().add(
                  const MovementsTypeChanged('INCOME'),
                );
              },
            ),
            AppGap.hSm,
            _FilterChip(
              label: 'Salidas',
              selected: selectedType == 'OUTCOME',
              onTap: () {
                context.read<MovementsBloc>().add(
                  const MovementsTypeChanged('OUTCOME'),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: selected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: selected ? AppColors.primary : Colors.transparent,
      ),
    );
  }
}
