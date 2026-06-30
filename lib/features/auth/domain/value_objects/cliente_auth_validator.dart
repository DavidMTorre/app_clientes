class ClienteAuthValidator {
  ClienteAuthValidator._();

  static const minUsuarioLength = 4;
  static const minPasswordLength = 6;

  static String? validarUsuario(String usuario) {
    final trimmed = usuario.trim();

    if (trimmed.isEmpty) {
      return 'El usuario no puede estar vacío';
    }

    if (trimmed.length < minUsuarioLength) {
      return 'El usuario debe tener al menos $minUsuarioLength caracteres';
    }

    return null;
  }

  static String? validarPassword(String password) {
    if (password.isEmpty) {
      return 'La contraseña no puede estar vacía';
    }

    if (password.length < minPasswordLength) {
      return 'La contraseña debe tener al menos $minPasswordLength caracteres';
    }

    return null;
  }

  static String? validarCredenciales({
    required String usuario,
    required String password,
  }) {
    final usuarioError = validarUsuario(usuario);
    if (usuarioError != null) {
      return usuarioError;
    }

    return validarPassword(password);
  }
}
