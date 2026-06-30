import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/app/santander_clientes_app.dart';
import 'package:app_clientes/core/network/network_monitor.dart';
import 'package:app_clientes/features/auth/domain/models/auth_result.dart';
import 'package:app_clientes/features/auth/domain/models/cliente_sesion_model.dart';
import 'package:app_clientes/features/auth/domain/services/cliente_auth_repository.dart';
import 'package:app_clientes/features/auth/presentation/states/auth_state.dart';
import 'package:app_clientes/features/auth/presentation/viewmodels/auth_viewmodel.dart';

void main() {
  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authViewModelProvider.overrideWith((ref) => _TestAuthViewModel()),
        ],
        child: const SantanderClientesApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Santander Clientes'), findsOneWidget);
    expect(find.text('Accede a tus productos financieros'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}

class _TestAuthViewModel extends AuthViewModel {
  _TestAuthViewModel()
      : super(
          repository: _MockAuthRepository(),
          networkMonitor: NetworkMonitor(),
        ) {
    state = AuthState.initial();
  }

  @override
  Future<void> inicializar() async {
    state = AuthState.initial();
  }
}

class _MockAuthRepository implements ClienteAuthRepository {
  @override
  Future<AuthResult> login({
    required String usuario,
    required String password,
    bool recordarme = false,
  }) async {
    return AuthResult.failure(mensaje: 'Mock login');
  }

  @override
  Future<void> logout() async {}

  @override
  Future<ClienteSesionModel?> obtenerSesion() async => null;

  @override
  Future<bool> tieneSesionActiva() async => false;

  @override
  Future<bool> sesionExpirada() async => false;

  @override
  Future<void> limpiarSesionExpirada() async {}

  @override
  Future<DateTime?> obtenerUltimoLogin() async => null;
}
