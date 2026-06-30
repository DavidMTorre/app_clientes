import 'cronograma_constants.dart';

abstract final class CronogramaCacheValidator {
  static bool esCacheValida(
    DateTime ultimaActualizacion, {
    DateTime? now,
  }) {
    return !esCacheExpirada(ultimaActualizacion, now: now);
  }

  static bool esCacheExpirada(
    DateTime ultimaActualizacion, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    return currentTime.isAfter(calcularExpiracion(ultimaActualizacion));
  }

  static DateTime calcularExpiracion(DateTime fecha) {
    return fecha.add(
      const Duration(hours: CronogramaConstants.cacheTtlHours),
    );
  }
}
