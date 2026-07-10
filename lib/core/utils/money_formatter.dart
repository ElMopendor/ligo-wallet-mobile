import 'package:intl/intl.dart';

class MoneyFormatter {
  static final _formatter = NumberFormat('#,##0.00', 'en_US');

  static String pen(num amount) {
    return 'S/ ${_formatter.format(amount)}';
  }
}
