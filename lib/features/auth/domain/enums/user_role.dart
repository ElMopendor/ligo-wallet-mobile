enum UserRole {
  admin,
  user;

  factory UserRole.fromValue(String value) {
    switch (value) {
      case 'ADMIN':
        return UserRole.admin;

      case 'USER':
        return UserRole.user;

      default:
        throw UnsupportedError('Unknown UserRole: $value');
    }
  }
}
