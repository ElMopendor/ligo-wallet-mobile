import 'package:equatable/equatable.dart';

class PublicUserEntity extends Equatable {
  const PublicUserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
  });

  final String id;
  final String name;
  final String email;
  final String phoneNumber;

  @override
  List<Object?> get props => [id, name, email, phoneNumber];
}
