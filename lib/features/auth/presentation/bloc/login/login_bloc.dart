import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/login_usecase.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required this.loginUseCase}) : super(const LoginState()) {
    on<LoginIdentifierChanged>((event, emit) {
      emit(
        state.copyWith(identifier: event.value, status: LoginStatus.initial),
      );
    });

    on<LoginPasswordChanged>((event, emit) {
      emit(state.copyWith(password: event.value, status: LoginStatus.initial));
    });

    on<LoginPasswordVisibilityToggled>((event, emit) {
      emit(state.copyWith(obscurePassword: !state.obscurePassword));
    });

    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginUseCase loginUseCase;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: LoginStatus.loading));

    final result = await loginUseCase(
      LoginParams(
        identifier: state.identifier.trim(),
        password: state.password,
      ),
    );

    result.fold(
      (failure) =>
          emit(state.copyWith(status: LoginStatus.failure, failure: failure)),
      (user) => emit(state.copyWith(status: LoginStatus.success, user: user)),
    );
  }
}
