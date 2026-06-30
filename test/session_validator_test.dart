import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/auth/domain/auth_constants.dart';
import 'package:app_clientes/features/auth/domain/session_validator.dart';

void main() {
  group('SessionValidator', () {
    test('expira sesión normal a las 24 horas', () {
      final fechaLogin = DateTime(2026, 1, 1, 10);

      expect(
        SessionValidator.isExpired(
          fechaLogin,
          false,
          now: fechaLogin.add(const Duration(hours: 23, minutes: 59)),
        ),
        isFalse,
      );

      expect(
        SessionValidator.isExpired(
          fechaLogin,
          false,
          now: fechaLogin.add(const Duration(hours: 24, minutes: 1)),
        ),
        isTrue,
      );
    });

    test('expira sesión recordarme a los 30 días', () {
      final fechaLogin = DateTime(2026, 1, 1, 10);

      expect(
        SessionValidator.isExpired(
          fechaLogin,
          true,
          now: fechaLogin.add(
            Duration(days: AuthConstants.rememberMeDurationDays - 1),
          ),
        ),
        isFalse,
      );

      expect(
        SessionValidator.isExpired(
          fechaLogin,
          true,
          now: fechaLogin.add(
            Duration(days: AuthConstants.rememberMeDurationDays, hours: 1),
          ),
        ),
        isTrue,
      );
    });
  });
}
