import 'package:connectivity_plus/connectivity_plus.dart';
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
import 'package:app_clientes/features/auth/presentation/states/auth_state.dart';
import 'package:app_clientes/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_cliente_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_estado_derivado.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_resumen_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_result.dart';
import 'package:app_clientes/features/dashboard/domain/services/dashboard_repository.dart';
import 'package:app_clientes/features/dashboard/presentation/screens/dashboard_home_screen.dart';
import 'package:app_clientes/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:app_clientes/features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:app_clientes/features/notificaciones/domain/models/dispositivo_cliente_model.dart'
    as notificaciones;
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_model.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_result.dart';
import 'package:app_clientes/features/notificaciones/domain/services/notificacion_repository.dart';
import 'package:app_clientes/features/notificaciones/presentation/states/notificacion_state.dart';
import 'package:app_clientes/features/notificaciones/presentation/viewmodels/notificacion_viewmodel.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_estado_derivado.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_result.dart';
import 'package:app_clientes/features/ofertas/domain/models/ofertas_resumen_model.dart';
import 'package:app_clientes/features/ofertas/domain/services/oferta_repository.dart';
import 'package:app_clientes/features/ofertas/presentation/states/oferta_state.dart';
import 'package:app_clientes/features/ofertas/presentation/viewmodels/oferta_viewmodel.dart';
import 'package:app_clientes/features/perfil/domain/models/dispositivo_cliente_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_cliente_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_estado_derivado.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_resumen_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_result.dart';
import 'package:app_clientes/features/perfil/domain/services/perfil_repository.dart';
import 'package:app_clientes/features/perfil/presentation/screens/perfil_screen.dart';
import 'package:app_clientes/features/perfil/presentation/states/perfil_state.dart';
import 'package:app_clientes/features/perfil/presentation/viewmodels/perfil_viewmodel.dart';
import 'package:app_clientes/features/perfil/presentation/widgets/dispositivo_cliente_card.dart';
import 'package:app_clientes/features/perfil/presentation/widgets/perfil_cliente_card.dart';
import 'package:app_clientes/features/perfil/presentation/widgets/perfil_empty_state.dart';
import 'package:app_clientes/features/perfil/presentation/widgets/perfil_estado_banner.dart';
import 'package:app_clientes/features/perfil/presentation/widgets/perfil_loading_view.dart';

void main() {
  PerfilClienteModel buildPerfil() {
    return PerfilClienteModel(
      id: 'cliente-1',
      nombres: 'Juan',
      apellidos: 'Pérez',
      tipoDocumento: 'DNI',
      numeroDocumento: '12345678',
      estado: 'activo',
      enListaNegra: false,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 6, 1),
      telefono: '999888777',
      email: 'juan@example.com',
      direccion: 'Av. Principal 123',
      ingresosEstimados: 3500,
      calificacionSbs: 'Normal',
    );
  }

  DispositivoClienteModel buildDispositivo() {
    return DispositivoClienteModel(
      id: 'dispositivo-1',
      clienteId: 'cliente-1',
      tokenFcm: 'token-fcm-abcdefghijklmnop',
      plataforma: 'android',
      activo: true,
      createdAt: DateTime(2026, 6, 1, 10),
    );
  }

  group('Perfil UI', () {
    testWidgets('PerfilScreen renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            perfilViewModelProvider.overrideWith(
              (ref) => _FakePerfilViewModel(
                PerfilState.initial().copyWith(
                  resumen: PerfilResumenModel(
                    perfil: buildPerfil(),
                    dispositivos: [buildDispositivo()],
                    estado: PerfilEstadoDerivado.actualizado,
                  ),
                  estadoUi: PerfilUiEstadoDerivado.actualizado,
                  estadoDominio: PerfilEstadoDerivado.actualizado,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const PerfilScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Perfil'), findsWidgets);
      expect(find.text('Juan Pérez'), findsWidgets);
      expect(find.text('Datos del cliente'), findsOneWidget);
      expect(find.text('Dispositivos registrados'), findsOneWidget);
    });

    testWidgets('PerfilEmptyState renderiza sinDatos', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: PerfilEmptyState(tipo: PerfilEmptyTipo.sinDatos),
          ),
        ),
      );

      expect(
        find.text('No hay información de perfil disponible.'),
        findsOneWidget,
      );
    });

    testWidgets('PerfilClienteCard renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: PerfilClienteCard(perfil: buildPerfil())),
        ),
      );

      expect(find.text('Datos del cliente'), findsOneWidget);
      expect(find.text('DNI 12345678'), findsOneWidget);
      expect(find.text('juan@example.com'), findsOneWidget);
      expect(find.text('ACTIVO'), findsOneWidget);
    });

    testWidgets('DispositivoClienteCard renderiza', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: DispositivoClienteCard(dispositivo: buildDispositivo()),
          ),
        ),
      );

      expect(find.text('Dispositivo'), findsOneWidget);
      expect(find.text('Android'), findsOneWidget);
      expect(find.text('ACTIVO'), findsOneWidget);
      expect(find.textContaining('token-fc'), findsOneWidget);
    });

    testWidgets('PerfilEstadoBanner visible en offline', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: PerfilEstadoBanner(
              estadoUi: PerfilUiEstadoDerivado.offline,
            ),
          ),
        ),
      );

      expect(
        find.text('Modo offline. Mostrando datos almacenados.'),
        findsOneWidget,
      );
    });

    testWidgets('PerfilLoadingView renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: PerfilLoadingView()),
        ),
      );

      expect(find.byType(PerfilLoadingView), findsOneWidget);
    });

    testWidgets('navegación Dashboard → /perfil', (
      WidgetTester tester,
    ) async {
      final dashboardResumen = DashboardResumenModel(
        cliente: const DashboardClienteModel(
          id: 'cliente-1',
          nombres: 'Juan',
          apellidos: 'Pérez',
          numeroDocumento: '12345678',
          estado: 'activo',
        ),
        creditos: const [],
        campanas: const [],
        alertas: const [],
        estado: DashboardEstadoDerivado.actualizado,
      );

      final router = GoRouter(
        initialLocation: '/dashboard',
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardHomeScreen(),
          ),
          GoRoute(
            path: '/perfil',
            builder: (context, state) => const PerfilScreen(),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardViewModelProvider.overrideWith(
              (ref) => _FakeDashboardViewModel(
                DashboardState.initial().copyWith(
                  dashboard: dashboardResumen,
                  estadoUi: DashboardUiEstadoDerivado.actualizado,
                  estadoDominio: DashboardEstadoDerivado.actualizado,
                ),
              ),
            ),
            notificacionViewModelProvider.overrideWith(
              (ref) => _FakeNotificacionViewModel(
                NotificacionState.initial(),
              ),
            ),
            authViewModelProvider.overrideWith(
              (ref) => _FakeAuthViewModel(AuthState.initial()),
            ),
            ofertaViewModelProvider.overrideWith(
              (ref) => _FakeOfertaViewModel(
                OfertaState.initial().copyWith(
                  resumen: const OfertasResumenModel(
                    ofertas: [],
                    creditosPreaprobados: [],
                    estado: OfertaEstadoDerivado.sinDatos,
                  ),
                ),
              ),
            ),
            perfilViewModelProvider.overrideWith(
              (ref) => _FakePerfilViewModel(
                PerfilState.initial().copyWith(
                  resumen: PerfilResumenModel(
                    perfil: buildPerfil(),
                    dispositivos: [buildDispositivo()],
                    estado: PerfilEstadoDerivado.actualizado,
                  ),
                  estadoUi: PerfilUiEstadoDerivado.actualizado,
                  estadoDominio: PerfilEstadoDerivado.actualizado,
                ),
              ),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.widgetWithText(TextButton, 'Perfil'),
        120,
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextButton, 'Perfil'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Perfil'));
      await tester.pumpAndSettle();

      expect(find.text('Datos del cliente'), findsOneWidget);
      expect(find.text('Dispositivos registrados'), findsOneWidget);
    });
  });
}

class _FakePerfilViewModel extends PerfilViewModel {
  _FakePerfilViewModel(PerfilState initialState)
      : super(
          repository: _MockPerfilRepository(),
          networkMonitor: _SilentNetworkMonitor(),
        ) {
    state = initialState;
  }

  @override
  Future<void> cargar() async {}
}

class _FakeDashboardViewModel extends DashboardViewModel {
  _FakeDashboardViewModel(DashboardState initialState)
      : super(
          repository: _MockDashboardRepository(),
          networkMonitor: _SilentNetworkMonitor(),
        ) {
    state = initialState;
  }

  @override
  Future<void> cargar() async {}
}

class _FakeNotificacionViewModel extends NotificacionViewModel {
  _FakeNotificacionViewModel(NotificacionState initialState)
      : super(
          repository: _MockNotificacionRepository(),
          networkMonitor: _SilentNetworkMonitor(),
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

class _FakeOfertaViewModel extends OfertaViewModel {
  _FakeOfertaViewModel(OfertaState initialState)
      : super(
          repository: _MockOfertaRepository(),
          networkMonitor: _SilentNetworkMonitor(),
        ) {
    state = initialState;
  }

  @override
  Future<void> cargar() async {}
}

class _FakeAuthViewModel extends AuthViewModel {
  _FakeAuthViewModel(AuthState initialState)
      : super(
          repository: _MockClienteAuthRepository(),
          networkMonitor: _SilentNetworkMonitor(),
        ) {
    state = initialState;
  }

  @override
  Future<void> inicializar() async {}
}

class _SilentNetworkMonitor extends NetworkMonitor {
  _SilentNetworkMonitor() : super(connectivity: Connectivity());

  @override
  Stream<bool> get onConnectivityChanged => const Stream<bool>.empty();

  @override
  Future<bool> isOnline() async => true;
}

class _MockPerfilRepository implements PerfilRepository {
  @override
  Future<void> eliminarCache(String clienteId) async {}

  @override
  Future<PerfilResumenModel> obtenerPerfil() async {
    return const PerfilResumenModel(
      perfil: null,
      dispositivos: [],
      estado: PerfilEstadoDerivado.sinDatos,
    );
  }

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async => null;

  @override
  Future<PerfilResult> sincronizarPerfil() async {
    return PerfilResult.success(mensaje: 'Mock sync');
  }
}

class _MockOfertaRepository implements OfertaRepository {
  @override
  Future<OfertasResumenModel> obtenerOfertas() async {
    return const OfertasResumenModel(
      ofertas: [],
      creditosPreaprobados: [],
      estado: OfertaEstadoDerivado.sinDatos,
    );
  }

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async => null;

  @override
  Future<OfertaResult> sincronizarOfertas() async {
    return OfertaResult.success(mensaje: 'Mock sync');
  }
}

class _MockDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardResumenModel?> obtenerDashboard() async => null;

  @override
  Future<DashboardResult> sincronizarDashboard() async {
    return DashboardResult.success(mensaje: 'Mock sync');
  }

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async => null;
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
  Future<void> registrarDispositivo(
    notificaciones.DispositivoClienteModel dispositivo,
  ) async {}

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
