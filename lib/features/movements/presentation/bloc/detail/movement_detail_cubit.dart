import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_movement_detail_usecase.dart';

part 'movement_detail_state.dart';

class MovementDetailCubit extends Cubit<MovementDetailState> {
  MovementDetailCubit({required this.getMovementDetailUseCase})
    : super(const MovementDetailInitial());

  final GetMovementDetailUseCase getMovementDetailUseCase;

  Future<void> load(String? id, MovementEntity? movement) async {
    if (movement != null) {
      emit(MovementDetailSuccess(movement));
      return;
    }

    if (id == null || id.isEmpty) {
      emit(
        const MovementDetailFailure(
          Failure(message: 'No se encontró el movimiento.'),
        ),
      );
      return;
    }

    emit(const MovementDetailLoading());

    final result = await getMovementDetailUseCase(GetMovementDetailParams(id));

    result.fold(
      (failure) => emit(MovementDetailFailure(failure)),
      (movement) => emit(MovementDetailSuccess(movement)),
    );
  }
}
