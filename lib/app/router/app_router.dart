import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/states/auth_state.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/creditos/presentation/screens/credito_detalle_screen.dart';
import '../../features/creditos/presentation/screens/creditos_screen.dart';
import '../../features/cronograma/presentation/screens/cronograma_screen.dart';
import '../../features/cronograma/presentation/screens/historial_pagos_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_home_screen.dart';
import '../../features/notificaciones/presentation/screens/notificaciones_screen.dart';
import '../../features/ofertas/presentation/screens/ofertas_screen.dart';
import '../../features/perfil/presentation/screens/perfil_screen.dart';
import '../../features/solicitudes/presentation/screens/nueva_solicitud_screen.dart';
import '../../features/solicitudes/presentation/screens/seguimiento_solicitudes_screen.dart';
import '../../features/auth/domain/models/auth_estado_derivado.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  Future.microtask(
    () => ref.read(authViewModelProvider.notifier).inicializar(),
  );

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authViewModelProvider);
      final estaAutenticado =
          ref.read(authViewModelProvider.notifier).estaAutenticado;
      final location = state.matchedLocation;

      if (authState.estadoUi == AuthUiEstadoDerivado.cargando) {
        return null;
      }

      final puedeAccederDashboard = estaAutenticado &&
          authState.estadoDominio == AuthEstadoDerivado.autenticado &&
          authState.estadoUi != AuthUiEstadoDerivado.sesionExpirada &&
          authState.estadoUi != AuthUiEstadoDerivado.bloqueado &&
          authState.estadoDominio != AuthEstadoDerivado.sesionExpirada &&
          authState.estadoDominio != AuthEstadoDerivado.bloqueado;

      if (puedeAccederDashboard && location == '/login') {
        return '/dashboard';
      }

      final esRutaProtegida = location == '/dashboard' ||
          location == '/creditos' ||
          location.startsWith('/creditos/') ||
          location == '/notificaciones' ||
          location == '/cronograma' ||
          location.startsWith('/cronograma/') ||
          location == '/ofertas' ||
          location == '/perfil' ||
          location == '/solicitudes/nueva' ||
          location == '/solicitudes/seguimiento';

      if (!puedeAccederDashboard && esRutaProtegida) {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardHomeScreen(),
      ),
      GoRoute(
        path: '/creditos',
        builder: (context, state) => const CreditosScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => CreditoDetalleScreen(
              creditoId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/notificaciones',
        builder: (context, state) => const NotificacionesScreen(),
      ),
      GoRoute(
        path: '/cronograma',
        builder: (context, state) => const CronogramaScreen(),
        routes: [
          GoRoute(
            path: 'pagos',
            builder: (context, state) => const HistorialPagosScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/ofertas',
        builder: (context, state) => const OfertasScreen(),
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) => const PerfilScreen(),
      ),
      GoRoute(
        path: '/solicitudes/nueva',
        builder: (context, state) => const NuevaSolicitudScreen(),
      ),
      GoRoute(
        path: '/solicitudes/seguimiento',
        builder: (context, state) => const SeguimientoSolicitudesScreen(),
      ),
    ],
  );
});

class _AuthRouterRefreshNotifier extends ChangeNotifier {
  _AuthRouterRefreshNotifier(this._ref) {
    _subscription = _ref.listen(authViewModelProvider, (_, _) {
      notifyListeners();
    });
  }

  final Ref _ref;
  late final ProviderSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}
