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
import 'package:app_clientes/features/notificaciones/domain/models/dispositivo_cliente_model.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_model.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_result.dart';
import 'package:app_clientes/features/notificaciones/domain/services/notificacion_repository.dart';
import 'package:app_clientes/features/notificaciones/presentation/states/notificacion_state.dart';
import 'package:app_clientes/features/notificaciones/presentation/viewmodels/notificacion_viewmodel.dart';
import 'package:app_clientes/features/ofertas/domain/models/credito_preaprobado_model.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_estado_derivado.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_model.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_result.dart';
import 'package:app_clientes/features/ofertas/domain/models/ofertas_resumen_model.dart';
import 'package:app_clientes/features/ofertas/domain/services/oferta_repository.dart';
import 'package:app_clientes/features/ofertas/presentation/screens/ofertas_screen.dart';
import 'package:app_clientes/features/ofertas/presentation/states/oferta_state.dart';
import 'package:app_clientes/features/ofertas/presentation/viewmodels/oferta_viewmodel.dart';
import 'package:app_clientes/features/ofertas/presentation/widgets/credito_preaprobado_card.dart';
import 'package:app_clientes/features/ofertas/presentation/widgets/oferta_card.dart';
import 'package:app_clientes/features/ofertas/presentation/widgets/ofertas_empty_state.dart';
import 'package:app_clientes/features/ofertas/presentation/widgets/ofertas_loading_view.dart';

void main() {
  OfertaModel buildOferta() {
    return OfertaModel(
      id: 'oferta-1',
      tipo: 'Refinanciamiento',
      activa: true,
      gestionada: false,
      createdAt: DateTime(2026, 6, 1),
      montoOfertado: 5000,
      fechaVencimiento: DateTime(2026, 12, 31),
    );
  }

  CreditoPreaprobadoModel buildCreditoPreaprobado() {
    return CreditoPreaprobadoModel(
      id: 'pre-1',
      clienteId: 'cliente-1',
      montoMaximo: 10000,
      vigenteEnRegistro: true,
      scoreConfianza: 80,
      scoreTransaccional: 75,
      segmento: 'PYME',
      createdAt: DateTime(2026, 6, 1),
      plazoSugeridoMeses: 24,
      teaReferencial: 18.5,
      fechaVencimiento: DateTime(2026, 12, 31),
    );
  }

  group('Ofertas UI', () {
    testWidgets('OfertasScreen renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ofertaViewModelProvider.overrideWith(
              (ref) => _FakeOfertaViewModel(
                OfertaState.initial().copyWith(
                  resumen: OfertasResumenModel(
                    ofertas: [buildOferta()],
                    creditosPreaprobados: [buildCreditoPreaprobado()],
                    estado: OfertaEstadoDerivado.actualizado,
                  ),
                  estadoUi: OfertaUiEstadoDerivado.actualizado,
                  estadoDominio: OfertaEstadoDerivado.actualizado,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const OfertasScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Ofertas para ti'), findsWidgets);
      expect(find.text('Campañas activas'), findsOneWidget);
      expect(find.text('Créditos preaprobados'), findsOneWidget);
      expect(find.text('Oferta Comercial'), findsOneWidget);
    });

    testWidgets('OfertaCard renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: OfertaCard(oferta: buildOferta())),
        ),
      );

      expect(find.text('Oferta Comercial'), findsOneWidget);
      expect(find.text('Refinanciamiento'), findsOneWidget);
      expect(find.text('VIGENTE'), findsOneWidget);
      expect(find.textContaining('S/ 5,000.00'), findsOneWidget);
    });

    testWidgets('CreditoPreaprobadoCard renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: CreditoPreaprobadoCard(credito: buildCreditoPreaprobado()),
          ),
        ),
      );

      expect(find.text('Crédito preaprobado'), findsOneWidget);
      expect(find.text('DISPONIBLE'), findsOneWidget);
      expect(find.text('PYME'), findsOneWidget);
      expect(find.textContaining('S/ 10,000.00'), findsOneWidget);
    });

    testWidgets('OfertasEmptyState renderiza sinDatos', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: OfertasEmptyState(tipo: OfertasEmptyTipo.sinDatos),
          ),
        ),
      );

      expect(find.text('No tienes ofertas disponibles.'), findsOneWidget);
    });

    testWidgets('OfertasLoadingView renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: OfertasLoadingView()),
        ),
      );

      expect(find.byType(OfertasLoadingView), findsOneWidget);
    });

    testWidgets('navegación Dashboard → /ofertas', (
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
            path: '/ofertas',
            builder: (context, state) => const OfertasScreen(),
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
                  resumen: OfertasResumenModel(
                    ofertas: [buildOferta()],
                    creditosPreaprobados: const [],
                    estado: OfertaEstadoDerivado.actualizado,
                  ),
                  estadoUi: OfertaUiEstadoDerivado.actualizado,
                  estadoDominio: OfertaEstadoDerivado.actualizado,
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
        find.text('Ofertas y Preaprobados'),
        120,
      );
      await tester.pumpAndSettle();

      expect(find.text('Ofertas y Preaprobados'), findsOneWidget);

      await tester.tap(find.text('Ofertas y Preaprobados'));
      await tester.pumpAndSettle();

      expect(find.text('Ofertas para ti'), findsWidgets);
      expect(find.text('Campañas activas'), findsOneWidget);
    });
  });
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
