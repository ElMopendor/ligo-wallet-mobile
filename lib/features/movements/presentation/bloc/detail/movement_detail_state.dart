part of 'movement_detail_cubit.dart';

sealed class MovementDetailState extends Equatable {
  const MovementDetailState();

  @override
  List<Object?> get props => [];
}

class MovementDetailInitial extends MovementDetailState {
  const MovementDetailInitial();
}

class MovementDetailLoading extends MovementDetailState {
  const MovementDetailLoading();
}

class MovementDetailSuccess extends MovementDetailState {
  const MovementDetailSuccess(this.movement);

  final MovementEntity movement;

  @override
  List<Object?> get props => [movement];
}

class MovementDetailFailure extends MovementDetailState {
  const MovementDetailFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
