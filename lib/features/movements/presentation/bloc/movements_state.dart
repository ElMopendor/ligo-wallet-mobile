part of 'movements_bloc.dart';

sealed class MovementsState extends Equatable {
  const MovementsState();

  @override
  List<Object?> get props => [];
}

class MovementsInitial extends MovementsState {
  const MovementsInitial();
}

class MovementsLoading extends MovementsState {
  const MovementsLoading();
}

class MovementsSuccess extends MovementsState {
  const MovementsSuccess({
    required this.items,
    required this.total,
    this.selectedType,
    this.search,
  });

  final List<MovementEntity> items;
  final int total;
  final String? selectedType;
  final String? search;

  @override
  List<Object?> get props => [items, total, selectedType, search];
}

class MovementsFailure extends MovementsState {
  const MovementsFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
