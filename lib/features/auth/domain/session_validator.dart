import 'auth_constants.dart';

abstract final class SessionValidator {
  static bool isExpired(
    DateTime fechaLogin,
    bool recordarme, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    return currentTime.isAfter(calculateExpiration(fechaLogin, recordarme));
  }

  static bool isExpiredByDate(
    DateTime fechaExpiracion, {
    DateTime? now,
  }) {
    return (now ?? DateTime.now()).isAfter(fechaExpiracion);
  }

  static DateTime calculateExpiration(DateTime fechaLogin, bool recordarme) {
    if (recordarme) {
      return fechaLogin.add(
        const Duration(days: AuthConstants.rememberMeDurationDays),
      );
    }

    return fechaLogin.add(
      const Duration(hours: AuthConstants.sessionDurationHours),
    );
  }
}
