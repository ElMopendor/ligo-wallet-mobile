class FieldValidators {
  const FieldValidators._();

  static String? fullName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Ingresa tu nombre completo.';
    }

    final words = name.split(RegExp(r'\s+'));

    if (words.length < 2) {
      return 'Ingresa nombres y apellidos.';
    }

    if (words.any((word) => word.length < 2)) {
      return 'Cada parte del nombre debe tener al menos 2 letras.';
    }

    if (RegExp(r'\d').hasMatch(name)) {
      return 'El nombre no debe contener números.';
    }

    return null;
  }

  static String? email(String? value) {
    final normalizedEmail = value?.trim() ?? '';

    if (normalizedEmail.isEmpty) {
      return 'Ingresa tu correo.';
    }

    final isValid = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(normalizedEmail);

    if (!isValid) {
      return 'Ingresa un correo válido.';
    }

    return null;
  }

  static String? phone(String? value) {
    final normalizedPhone = _onlyDigits(value);

    if (normalizedPhone.isEmpty) {
      return 'Ingresa tu número de teléfono.';
    }

    if (!RegExp(r'^9\d{8}$').hasMatch(normalizedPhone)) {
      return 'Ingresa un celular peruano válido.';
    }

    return null;
  }

  static String? emailOrPhone(String? value) {
    final input = value?.trim() ?? '';

    if (input.isEmpty) {
      return 'Ingresa tu correo o número de teléfono.';
    }

    if (input.contains('@')) {
      final emailError = email(input);
      return emailError == null
          ? null
          : 'Ingresa un correo electrónico válido.';
    }

    final phoneError = phone(input);
    return phoneError == null
        ? null
        : 'Ingresa un correo o celular peruano válido.';
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    return null;
  }

  static String _onlyDigits(String? value) {
    return value?.replaceAll(RegExp(r'\D'), '') ?? '';
  }
}
