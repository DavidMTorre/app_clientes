import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/creditos/domain/credito_cache_validator.dart';
import 'package:app_clientes/features/creditos/domain/credito_constants.dart';

void main() {
  group('CreditoCacheValidator', () {
    test('cache válida dentro de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        CreditoCacheValidator.esCacheValida(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isTrue,
      );
      expect(
        CreditoCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isFalse,
      );
    });

    test('cache expirada después de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        CreditoCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(
            Duration(hours: CreditoConstants.cacheTtlHours, minutes: 1),
          ),
        ),
        isTrue,
      );
    });

    test('calcularExpiracion suma TTL configurado', () {
      final fecha = DateTime(2026, 1, 1, 8);

      expect(
        CreditoCacheValidator.calcularExpiracion(fecha),
        fecha.add(const Duration(hours: CreditoConstants.cacheTtlHours)),
      );
    });

    test('expiración personalizada con now explícito', () {
      final ultimaActualizacion = DateTime(2026, 6, 17, 10);
      final now = DateTime(2026, 6, 19, 12);

      expect(
        CreditoCacheValidator.esCacheExpirada(
          ultimaActualizacion,
          now: now,
        ),
        isTrue,
      );
      expect(
        CreditoCacheValidator.esCacheValida(
          ultimaActualizacion,
          now: now,
        ),
        isFalse,
      );
    });
  });
}
