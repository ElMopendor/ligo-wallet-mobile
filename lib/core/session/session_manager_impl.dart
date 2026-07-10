import 'dart:async';

import 'package:ligo_wallet_app/core/session/session_manager.dart';
import 'package:ligo_wallet_app/core/storage/secure_storage_service.dart';

class SessionManagerImpl implements SessionManager {
  SessionManagerImpl(this._storageService);

  final SecureStorageService _storageService;
  final _controller = StreamController<void>.broadcast();

  @override
  Stream<void> get sessionExpired => _controller.stream;

  bool _loggingOut = false;

  @override
  Future<void> forceLogout() async {
    if (_loggingOut) return;

    _loggingOut = true;

    print('SESSION MANAGER: clearing tokens');
    await _storageService.clearTokens();

    print('SESSION MANAGER: emitting expired');
    _controller.add(null);
  }

  @override
  void reset() {
    _loggingOut = false;
  }

  void dispose() {
    _controller.close();
  }
}
