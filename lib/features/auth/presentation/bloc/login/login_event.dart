part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

class LoginIdentifierChanged extends LoginEvent {
  const LoginIdentifierChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

class LoginPasswordChanged extends LoginEvent {
  const LoginPasswordChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

class LoginPasswordVisibilityToggled extends LoginEvent {
  const LoginPasswordVisibilityToggled();
}

class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}
