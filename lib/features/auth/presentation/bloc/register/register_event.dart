part of 'register_bloc.dart';

sealed class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

class RegisterNameChanged extends RegisterEvent {
  const RegisterNameChanged(this.value);
  final String value;

  @override
  List<Object?> get props => [value];
}

class RegisterEmailChanged extends RegisterEvent {
  const RegisterEmailChanged(this.value);
  final String value;

  @override
  List<Object?> get props => [value];
}

class RegisterPhoneChanged extends RegisterEvent {
  const RegisterPhoneChanged(this.value);
  final String value;

  @override
  List<Object?> get props => [value];
}

class RegisterPasswordChanged extends RegisterEvent {
  const RegisterPasswordChanged(this.value);
  final String value;

  @override
  List<Object?> get props => [value];
}

class RegisterPasswordVisibilityToggled extends RegisterEvent {
  const RegisterPasswordVisibilityToggled();
}

class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted();
}
