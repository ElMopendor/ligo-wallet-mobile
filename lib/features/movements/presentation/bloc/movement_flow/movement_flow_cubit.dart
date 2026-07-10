import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_return_target.dart';

class MovementFlowCubit extends Cubit<MovementReturnTarget> {
  MovementFlowCubit() : super(MovementReturnTarget.movements);

  void setReturnTarget(MovementReturnTarget target) => emit(target);
}
