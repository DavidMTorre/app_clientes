import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/dashboard/domain/dashboard_cache_validator.dart';
import 'package:app_clientes/features/dashboard/domain/dashboard_constants.dart';

void main() {
  group('DashboardCacheValidator', () {
    test('cache válida dentro de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        DashboardCacheValidator.esCacheValida(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isTrue,
      );
      expect(
        DashboardCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(const Duration(hours: 23)),
        ),
        isFalse,
      );
    });

    test('cache expirada después de 24 horas', () {
      final fecha = DateTime(2026, 6, 19, 10);

      expect(
        DashboardCacheValidator.esCacheExpirada(
          fecha,
          now: fecha.add(
            Duration(hours: DashboardConstants.cacheTtlHours, minutes: 1),
          ),
        ),
        isTrue,
      );
    });

    test('calcularExpiracion suma TTL configurado', () {
      final fecha = DateTime(2026, 1, 1, 8);

      expect(
        DashboardCacheValidator.calcularExpiracion(fecha),
        fecha.add(const Duration(hours: DashboardConstants.cacheTtlHours)),
      );
    });
  });
}
