import 'package:ligo_wallet_app/features/auth/domain/enums/user_role.dart';

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.user:
        return 'Cliente';
    }
  }
}
