part of 'register_bloc.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.name = '',
    this.email = '',
    this.phoneNumber = '',
    this.password = '',
    this.obscurePassword = true,
    this.status = RegisterStatus.initial,
    this.errorMessage,
  });

  final String name;
  final String email;
  final String phoneNumber;
  final String password;
  final bool obscurePassword;
  final RegisterStatus status;
  final String? errorMessage;

  RegisterState copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    String? password,
    bool? obscurePassword,
    RegisterStatus? status,
    String? errorMessage,
  }) {
    return RegisterState(
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    name,
    email,
    phoneNumber,
    password,
    obscurePassword,
    status,
    errorMessage,
  ];
}
