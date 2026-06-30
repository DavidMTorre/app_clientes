import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/perfil/domain/perfil_cache_validator.dart';
import 'package:app_clientes/features/perfil/domain/perfil_constants.dart';

void main() {
  group('PerfilCacheValidator', () {
    test('cache válida dentro de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        PerfilCacheValidator.esCacheValida(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isTrue,
      );
      expect(
        PerfilCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isFalse,
      );
    });

    test('cache expirada después de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        PerfilCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(
            Duration(hours: PerfilConstants.cacheTtlHours, minutes: 1),
          ),
        ),
        isTrue,
      );
    });

    test('fecha null se considera expirada e inválida', () {
      expect(PerfilCacheValidator.esCacheValida(null), isFalse);
      expect(PerfilCacheValidator.esCacheExpirada(null), isTrue);
    });

    test('expiración exacta en límite TTL', () {
      final fecha = DateTime(2026, 6, 19, 10);
      final expiracion = PerfilCacheValidator.calcularExpiracion(fecha);

      expect(
        PerfilCacheValidator.esCacheExpirada(fecha, now: expiracion),
        isFalse,
      );
      expect(
        PerfilCacheValidator.esCacheExpirada(
          fecha,
          now: expiracion.add(const Duration(milliseconds: 1)),
        ),
        isTrue,
      );
    });

    test('calcularExpiracion suma TTL configurado', () {
      final fecha = DateTime(2026, 1, 1, 8);

      expect(
        PerfilCacheValidator.calcularExpiracion(fecha),
        fecha.add(const Duration(hours: PerfilConstants.cacheTtlHours)),
      );
    });
  });
}
