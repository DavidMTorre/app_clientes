import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/cronograma/domain/cronograma_cache_validator.dart';
import 'package:app_clientes/features/cronograma/domain/cronograma_constants.dart';

void main() {
  group('CronogramaCacheValidator', () {
    test('cache válida dentro de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        CronogramaCacheValidator.esCacheValida(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isTrue,
      );
      expect(
        CronogramaCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isFalse,
      );
    });

    test('cache expirada después de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        CronogramaCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(
            Duration(hours: CronogramaConstants.cacheTtlHours, minutes: 1),
          ),
        ),
        isTrue,
      );
    });

    test('calcularExpiracion suma TTL configurado', () {
      final fecha = DateTime(2026, 1, 1, 8);

      expect(
        CronogramaCacheValidator.calcularExpiracion(fecha),
        fecha.add(const Duration(hours: CronogramaConstants.cacheTtlHours)),
      );
    });

    test('expiración personalizada con now explícito', () {
      final ultimaActualizacion = DateTime(2026, 6, 17, 10);
      final now = DateTime(2026, 6, 19, 12);

      expect(
        CronogramaCacheValidator.esCacheExpirada(
          ultimaActualizacion,
          now: now,
        ),
        isTrue,
      );
      expect(
        CronogramaCacheValidator.esCacheValida(
          ultimaActualizacion,
          now: now,
        ),
        isFalse,
      );
    });

    test('fecha futura mantiene cache válida', () {
      final ultimaActualizacion = DateTime(2026, 6, 25, 10);
      final now = DateTime(2026, 6, 19, 10);

      expect(
        CronogramaCacheValidator.esCacheValida(
          ultimaActualizacion,
          now: now,
        ),
        isTrue,
      );
      expect(
        CronogramaCacheValidator.esCacheExpirada(
          ultimaActualizacion,
          now: now,
        ),
        isFalse,
      );
    });
  });
}
