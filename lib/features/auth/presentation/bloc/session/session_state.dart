part of 'session_cubit.dart';

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

class SessionInitial extends SessionState {
  const SessionInitial();
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

class SessionAuthenticated extends SessionState {
  const SessionAuthenticated(this.user);

  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

class SessionExpired extends SessionState {
  const SessionExpired();
}

class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}
