import 'package:ligo_wallet_app/features/movements/domain/enums/movement_type.dart';

extension MovementTypeLabel on MovementType {
  String get label {
    switch (this) {
      case MovementType.income:
        return 'Ingreso';
      case MovementType.outcome:
        return 'Salida';
    }
  }
}
