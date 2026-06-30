import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/ofertas/domain/oferta_cache_validator.dart';
import 'package:app_clientes/features/ofertas/domain/oferta_constants.dart';

void main() {
  group('OfertaCacheValidator', () {
    test('cache válida dentro de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        OfertaCacheValidator.esCacheValida(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isTrue,
      );
      expect(
        OfertaCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isFalse,
      );
    });

    test('cache expirada después de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        OfertaCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(
            Duration(hours: OfertaConstants.cacheTtlHours, minutes: 1),
          ),
        ),
        isTrue,
      );
    });

    test('fecha null se considera expirada e inválida', () {
      expect(OfertaCacheValidator.esCacheValida(null), isFalse);
      expect(OfertaCacheValidator.esCacheExpirada(null), isTrue);
    });

    test('expiración exacta en límite TTL', () {
      final fecha = DateTime(2026, 6, 19, 10);
      final expiracion = OfertaCacheValidator.calcularExpiracion(fecha);

      expect(
        OfertaCacheValidator.esCacheExpirada(fecha, now: expiracion),
        isFalse,
      );
      expect(
        OfertaCacheValidator.esCacheExpirada(
          fecha,
          now: expiracion.add(const Duration(milliseconds: 1)),
        ),
        isTrue,
      );
    });

    test('calcularExpiracion suma TTL configurado', () {
      final fecha = DateTime(2026, 1, 1, 8);

      expect(
        OfertaCacheValidator.calcularExpiracion(fecha),
        fecha.add(const Duration(hours: OfertaConstants.cacheTtlHours)),
      );
    });
  });
}
