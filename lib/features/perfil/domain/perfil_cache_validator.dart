import 'perfil_constants.dart';

abstract final class PerfilCacheValidator {
  static bool esCacheValida(
    DateTime? ultimaActualizacion, {
    DateTime? now,
  }) {
    if (ultimaActualizacion == null) {
      return false;
    }

    return !esCacheExpirada(ultimaActualizacion, now: now);
  }

  static bool esCacheExpirada(
    DateTime? ultimaActualizacion, {
    DateTime? now,
  }) {
    if (ultimaActualizacion == null) {
      return true;
    }

    final currentTime = now ?? DateTime.now();
    return currentTime.isAfter(calcularExpiracion(ultimaActualizacion));
  }

  static DateTime calcularExpiracion(DateTime fecha) {
    return fecha.add(
      const Duration(hours: PerfilConstants.cacheTtlHours),
    );
  }
}
