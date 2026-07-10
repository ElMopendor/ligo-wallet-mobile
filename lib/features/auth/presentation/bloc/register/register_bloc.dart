import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/register_usecase.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({required this.registerUseCase}) : super(const RegisterState()) {
    on<RegisterNameChanged>((event, emit) {
      emit(state.copyWith(name: event.value, status: RegisterStatus.initial));
    });

    on<RegisterEmailChanged>((event, emit) {
      emit(state.copyWith(email: event.value, status: RegisterStatus.initial));
    });

    on<RegisterPhoneChanged>((event, emit) {
      emit(
        state.copyWith(
          phoneNumber: event.value,
          status: RegisterStatus.initial,
        ),
      );
    });

    on<RegisterPasswordChanged>((event, emit) {
      emit(
        state.copyWith(password: event.value, status: RegisterStatus.initial),
      );
    });

    on<RegisterPasswordVisibilityToggled>((event, emit) {
      emit(state.copyWith(obscurePassword: !state.obscurePassword));
    });

    on<RegisterSubmitted>(_onSubmitted);
  }

  final RegisterUseCase registerUseCase;

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    emit(state.copyWith(status: RegisterStatus.loading));

    final result = await registerUseCase(
      RegisterParams(
        name: state.name.trim(),
        email: state.email.trim(),
        phoneNumber: state.phoneNumber.trim(),
        password: state.password,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RegisterStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: RegisterStatus.success)),
    );
  }
}
