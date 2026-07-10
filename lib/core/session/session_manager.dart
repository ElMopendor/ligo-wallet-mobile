abstract class SessionManager {
  void reset();
  Future<void> forceLogout();
  Stream<void> get sessionExpired;
}
