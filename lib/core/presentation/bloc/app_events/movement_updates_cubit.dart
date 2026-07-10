import 'package:flutter_bloc/flutter_bloc.dart';

class MovementUpdatesCubit extends Cubit<int> {
  MovementUpdatesCubit() : super(0);

  void notifyUpdated() => emit(state + 1);
}
