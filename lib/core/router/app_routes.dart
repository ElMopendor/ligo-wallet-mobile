class AppRoutes {
  const AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const profile = '/profile';

  static const movements = '/movements';
  static const movementsHistory = '/movements/history';
  static const receiveMoney = '/movements/receive';
  static const transferMoney = '/movements/transfer';
  static const transferIntent = '/movements/transfer/intent';
  static const qrScanner = '/movements/transfer/qr-scanner';

  static const movementDetail = '/movements/:id';

  static String movementDetailPath(String id) => '/movements/$id';
}

class AppRouteSegments {
  const AppRouteSegments._();

  static const history = 'history';
  static const receive = 'receive';
  static const transfer = 'transfer';
  static const intent = 'intent';
  static const qrScanner = 'qr-scanner';
  static const movementId = ':id';
}
