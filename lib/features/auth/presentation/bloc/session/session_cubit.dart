import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/session/session_manager.dart';

import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/get_current_user_usecase.dart';
import '../../../domain/usecases/logout_usecase.dart';

part 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required this.getCurrentUserUseCase,
    required this.logoutUseCase,
    required this.sessionManager,
  }) : super(const SessionInitial()) {
    _sessionExpiredSubscription = sessionManager.sessionExpired.listen((_) {
      if (_initialCheckCompleted) {
        emit(const SessionExpired());
        return;
      }

      emit(const SessionUnauthenticated());
    });
  }

  final GetCurrentUserUseCase getCurrentUserUseCase;
  final LogoutUseCase logoutUseCase;

  final SessionManager sessionManager;
  late final StreamSubscription<void> _sessionExpiredSubscription;

  bool _initialCheckCompleted = false;

  Future<void> checkSession() async {
    emit(const SessionLoading());

    final result = await getCurrentUserUseCase(const NoParams());

    result.fold(
      (_) {
        _initialCheckCompleted = true;
        emit(const SessionUnauthenticated());
      },
      (user) {
        _initialCheckCompleted = true;
        sessionManager.reset();
        emit(SessionAuthenticated(user));
      },
    );
  }

  void setAuthenticated(UserEntity user) {
    sessionManager.reset();
    emit(SessionAuthenticated(user));
  }

  Future<void> logout() async {
    emit(const SessionLoading());
    await logoutUseCase(const NoParams());
    emit(const SessionUnauthenticated());
  }

  @override
  Future<void> close() {
    _sessionExpiredSubscription.cancel();
    return super.close();
  }
}
