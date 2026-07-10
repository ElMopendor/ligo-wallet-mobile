import 'package:equatable/equatable.dart';

class ContactEntity extends Equatable {
  const ContactEntity({required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  List<Object?> get props => [name, phone];
}
