import 'package:ligo_wallet_app/features/movements/domain/entities/public_user_entity.dart';

class PublicUserModel extends PublicUserEntity {
  const PublicUserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phoneNumber,
  });

  factory PublicUserModel.fromJson(Map<String, dynamic> json) {
    return PublicUserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String,
    );
  }
}
