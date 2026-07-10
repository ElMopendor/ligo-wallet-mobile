part of 'movements_bloc.dart';

sealed class MovementsEvent extends Equatable {
  const MovementsEvent();

  @override
  List<Object?> get props => [];
}

class RecentMovementsRequested extends MovementsEvent {
  const RecentMovementsRequested();
}

class MovementsRequested extends MovementsEvent {
  const MovementsRequested();
}

class MovementsRefreshed extends MovementsEvent {
  const MovementsRefreshed();
}

class MovementsSearchChanged extends MovementsEvent {
  const MovementsSearchChanged(this.search);

  final String search;

  @override
  List<Object?> get props => [search];
}

class MovementsTypeChanged extends MovementsEvent {
  const MovementsTypeChanged(this.type);

  final String? type;

  @override
  List<Object?> get props => [type];
}
