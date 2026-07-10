import 'package:ligo_wallet_app/features/movements/domain/enums/movement_status.dart';

extension MovementStatusLabel on MovementStatus {
  String get label {
    switch (this) {
      case MovementStatus.pending:
        return 'Pendiente';
      case MovementStatus.completed:
        return 'Completado';
      case MovementStatus.failed:
        return 'Fallido';
      case MovementStatus.cancelled:
        return 'Cancelado';
    }
  }
}
