part of 'login_bloc.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.identifier = '',
    this.password = '',
    this.obscurePassword = true,
    this.status = LoginStatus.initial,
    this.user,
    this.failure,
  });

  final String identifier;
  final String password;
  final bool obscurePassword;
  final LoginStatus status;
  final UserEntity? user;
  final Failure? failure;

  LoginState copyWith({
    String? identifier,
    String? password,
    bool? obscurePassword,
    LoginStatus? status,
    UserEntity? user,
    Failure? failure,
  }) {
    return LoginState(
      identifier: identifier ?? this.identifier,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      status: status ?? this.status,
      user: user ?? this.user,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [identifier, password, obscurePassword, status, user, failure];
}
