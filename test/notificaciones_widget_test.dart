import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:app_clientes/app/theme/app_theme.dart';
import 'package:app_clientes/core/network/network_monitor.dart';
import 'package:app_clientes/core/services/notification_service.dart';
import 'package:app_clientes/features/auth/domain/models/auth_result.dart';
import 'package:app_clientes/features/auth/domain/models/cliente_sesion_model.dart';
import 'package:app_clientes/features/auth/domain/services/cliente_auth_repository.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_estado_derivado.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_model.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_result.dart';
import 'package:app_clientes/features/notificaciones/domain/models/dispositivo_cliente_model.dart';
import 'package:app_clientes/features/notificaciones/domain/services/notificacion_repository.dart';
import 'package:app_clientes/features/notificaciones/presentation/screens/notificaciones_screen.dart';
import 'package:app_clientes/features/notificaciones/presentation/states/notificacion_state.dart';
import 'package:app_clientes/features/notificaciones/presentation/viewmodels/notificacion_viewmodel.dart';
import 'package:app_clientes/features/notificaciones/presentation/widgets/notificacion_card.dart';

void main() {
  final sampleNotificacion = NotificacionModel(
    id: 'notif-1',
    clienteId: 'cliente-1',
    titulo: 'Pago recibido',
    mensaje: 'Su pago fue procesado correctamente.',
    leida: false,
    fechaEnvio: DateTime(2026, 6, 19, 10),
  );

  group('Notificaciones UI', () {
    testWidgets('NotificacionesScreen renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificacionViewModelProvider.overrideWith(
              (ref) => _FakeNotificacionViewModel(
                NotificacionState.initial().copyWith(
                  notificaciones: [sampleNotificacion],
                  estadoUi: NotificacionUiEstadoDerivado.actualizado,
                  estadoDominio: NotificacionEstadoDerivado.actualizado,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const NotificacionesScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Notificaciones'), findsOneWidget);
      expect(find.text('Bandeja de notificaciones'), findsOneWidget);
      expect(find.text('Pago recibido'), findsOneWidget);
    });

    testWidgets('estado sinDatos renderiza mensaje vacío', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificacionViewModelProvider.overrideWith(
              (ref) => _FakeNotificacionViewModel(
                NotificacionState.initial().copyWith(
                  estadoUi: NotificacionUiEstadoDerivado.sinDatos,
                  estadoDominio: NotificacionEstadoDerivado.sinDatos,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const NotificacionesScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Aún no tienes notificaciones registradas.'),
        findsOneWidget,
      );
    });

    testWidgets('NotificacionCard renderiza título', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: NotificacionCard(
              notificacion: sampleNotificacion,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Pago recibido'), findsOneWidget);
      expect(
        find.text('Su pago fue procesado correctamente.'),
        findsOneWidget,
      );
    });

    testWidgets('botón volver navega hacia atrás', (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () => context.push('/notificaciones'),
                child: const Text('Ir a notificaciones'),
              ),
            ),
          ),
          GoRoute(
            path: '/notificaciones',
            builder: (context, state) => ProviderScope(
              overrides: [
                notificacionViewModelProvider.overrideWith(
                  (ref) => _FakeNotificacionViewModel(
                    NotificacionState.initial().copyWith(
                      notificaciones: [sampleNotificacion],
                      estadoUi: NotificacionUiEstadoDerivado.actualizado,
                      estadoDominio: NotificacionEstadoDerivado.actualizado,
                    ),
                  ),
                ),
              ],
              child: const NotificacionesScreen(),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('Ir a notificaciones'));
      await tester.pumpAndSettle();
      expect(find.text('Notificaciones'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text('Ir a notificaciones'), findsOneWidget);
    });
  });
}

class _FakeNotificacionViewModel extends NotificacionViewModel {
  _FakeNotificacionViewModel(NotificacionState initialState)
      : super(
          repository: _MockNotificacionRepository(),
          networkMonitor: NetworkMonitor(),
          notificationService: NotificationService(),
          authRepository: _MockClienteAuthRepository(),
        ) {
    state = initialState;
  }

  @override
  Future<void> cargar() async {}

  @override
  Future<void> registrarDispositivo() async {}
}

class _MockNotificacionRepository implements NotificacionRepository {
  @override
  Future<void> marcarComoLeida(String notificacionId) async {}

  @override
  Future<void> marcarTodasComoLeidas() async {}

  @override
  Future<List<NotificacionModel>> obtenerNotificaciones() async => const [];

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async => null;

  @override
  Future<void> registrarDispositivo(DispositivoClienteModel dispositivo) async {}

  @override
  Future<NotificacionResult> sincronizarNotificaciones() async {
    return NotificacionResult.success(mensaje: 'Mock sync');
  }
}

class _MockClienteAuthRepository implements ClienteAuthRepository {
  @override
  Future<void> limpiarSesionExpirada() async {}

  @override
  Future<AuthResult> login({
    required String usuario,
    required String password,
    bool recordarme = false,
  }) async {
    return AuthResult.failure(mensaje: 'Mock');
  }

  @override
  Future<void> logout() async {}

  @override
  Future<ClienteSesionModel?> obtenerSesion() async => null;

  @override
  Future<DateTime?> obtenerUltimoLogin() async => null;

  @override
  Future<bool> sesionExpirada() async => false;

  @override
  Future<bool> tieneSesionActiva() async => false;
}
