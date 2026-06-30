import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/notificaciones/domain/notificacion_cache_validator.dart';
import 'package:app_clientes/features/notificaciones/domain/notificacion_constants.dart';

void main() {
  group('NotificacionCacheValidator', () {
    test('cache válida dentro de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        NotificacionCacheValidator.esCacheValida(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isTrue,
      );
      expect(
        NotificacionCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isFalse,
      );
    });

    test('cache expirada después de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        NotificacionCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(
            Duration(hours: NotificacionConstants.cacheTtlHours, minutes: 1),
          ),
        ),
        isTrue,
      );
    });

    test('calcularExpiracion suma TTL configurado', () {
      final fecha = DateTime(2026, 1, 1, 8);

      expect(
        NotificacionCacheValidator.calcularExpiracion(fecha),
        fecha.add(const Duration(hours: NotificacionConstants.cacheTtlHours)),
      );
    });

    test('expiración personalizada con now explícito', () {
      final ultimaActualizacion = DateTime(2026, 6, 17, 10);
      final now = DateTime(2026, 6, 19, 12);

      expect(
        NotificacionCacheValidator.esCacheExpirada(
          ultimaActualizacion,
          now: now,
        ),
        isTrue,
      );
      expect(
        NotificacionCacheValidator.esCacheValida(
          ultimaActualizacion,
          now: now,
        ),
        isFalse,
      );
    });
  });
}
