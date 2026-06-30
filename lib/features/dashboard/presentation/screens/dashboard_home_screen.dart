import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../notificaciones/presentation/states/notificacion_state.dart';
import '../../../notificaciones/presentation/viewmodels/notificacion_viewmodel.dart';
import '../states/dashboard_state.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../../../solicitudes/presentation/widgets/dashboard_solicitud_card.dart';
import '../widgets/dashboard_alerta_card.dart';
import '../widgets/dashboard_campana_card.dart';
import '../widgets/dashboard_credito_card.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/dashboard_estado_banner.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_loading_view.dart';
import '../widgets/dashboard_resumen_card.dart';

class DashboardHomeScreen extends ConsumerStatefulWidget {
  const DashboardHomeScreen({super.key});

  @override
  ConsumerState<DashboardHomeScreen> createState() =>
      _DashboardHomeScreenState();
}

class _DashboardHomeScreenState extends ConsumerState<DashboardHomeScreen> {
  final _scrollController = ScrollController();
  var _cargaSolicitada = false;
  var _notificacionesCargaSolicitada = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _solicitarCarga();
      _solicitarNotificacionesCarga();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _solicitarCarga() {
    if (_cargaSolicitada) {
      return;
    }

    final dashboardState = ref.read(dashboardViewModelProvider);
    if (dashboardState.dashboard != null ||
        dashboardState.estadoUi == DashboardUiEstadoDerivado.cargando) {
      return;
    }

    _cargaSolicitada = true;
    ref.read(dashboardViewModelProvider.notifier).cargar();
  }

  void _solicitarNotificacionesCarga() {
    if (_notificacionesCargaSolicitada) {
      return;
    }

    final notificacionState = ref.read(notificacionViewModelProvider);
    if (notificacionState.notificaciones.isNotEmpty ||
        notificacionState.estadoUi ==
            NotificacionUiEstadoDerivado.cargando) {
      return;
    }

    _notificacionesCargaSolicitada = true;
    ref.read(notificacionViewModelProvider.notifier).cargar();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardViewModelProvider);
    final dashboardVm = ref.read(dashboardViewModelProvider.notifier);
    final authVm = ref.read(authViewModelProvider.notifier);
    ref.watch(notificacionViewModelProvider);
    final notificacionVm = ref.read(notificacionViewModelProvider.notifier);
    final cantidadNoLeidas = notificacionVm.cantidadNoLeidas;

    return Scaffold(
      body: SafeArea(
        child: _buildBody(
          dashboardState,
          cantidadNoLeidas: cantidadNoLeidas,
          onRefresh: dashboardVm.refrescar,
          onLogout: authVm.logout,
        ),
      ),
    );
  }

  Widget _buildBody(
    DashboardState state, {
    required int cantidadNoLeidas,
    required Future<void> Function() onRefresh,
    required Future<void> Function() onLogout,
  }) {
    if (state.estadoUi == DashboardUiEstadoDerivado.cargando &&
        state.dashboard == null) {
      return const DashboardLoadingView();
    }

    if (state.estadoUi == DashboardUiEstadoDerivado.sinDatos &&
        state.dashboard == null) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            DashboardHeader(
              dashboard: null,
              onLogout: onLogout,
            ),
            const SizedBox(height: 16),
            DashboardEstadoBanner(
              estadoUi: state.estadoUi,
              mensaje: state.mensaje,
            ),
            const SizedBox(height: 16),
            DashboardEmptyState(
              type: state.online
                  ? DashboardEmptyType.sinDatos
                  : DashboardEmptyType.sinConexion,
            ),
          ],
        ),
      );
    }

    final dashboard = state.dashboard;
    if (dashboard == null) {
      return const DashboardLoadingView();
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          DashboardHeader(
            dashboard: dashboard,
            onLogout: onLogout,
          ),
          const SizedBox(height: 16),
          DashboardEstadoBanner(
            estadoUi: state.estadoUi,
            mensaje: state.mensaje,
          ),
          const SizedBox(height: 16),
          DashboardResumenCard(dashboard: dashboard),
          const SizedBox(height: 16),
          const DashboardSolicitudCard(),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionTitle(title: 'Créditos'),
              TextButton.icon(
                onPressed: () => context.push('/creditos'),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Ver todos'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (dashboard.creditos.isEmpty)
            const DashboardEmptyState(type: DashboardEmptyType.sinCreditos)
          else
            ...dashboard.creditos.map(
              (credito) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DashboardCreditoCard(credito: credito),
              ),
            ),
          const SizedBox(height: 24),
          _SectionTitle(title: 'Campañas'),
          const SizedBox(height: 8),
          if (dashboard.campanas.isEmpty)
            const DashboardEmptyState(type: DashboardEmptyType.sinCampanas)
          else
            ...dashboard.campanas.map(
              (campana) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DashboardCampanaCard(campana: campana),
              ),
            ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionTitle(title: 'Ofertas'),
              TextButton.icon(
                onPressed: () => context.push('/ofertas'),
                icon: const Icon(Icons.local_offer_outlined),
                label: const Text('Ofertas y Preaprobados'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionTitle(title: 'Notificaciones'),
              TextButton.icon(
                onPressed: () => context.push('/notificaciones'),
                icon: Badge(
                  isLabelVisible: cantidadNoLeidas > 0,
                  label: Text('$cantidadNoLeidas'),
                  child: const Icon(Icons.notifications_outlined),
                ),
                label: const Text('Ver bandeja'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionTitle(title: 'Perfil'),
              TextButton.icon(
                onPressed: () => context.push('/perfil'),
                icon: const Icon(Icons.person),
                label: const Text('Perfil'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: 'Alertas'),
          const SizedBox(height: 8),
          if (dashboard.alertas.isEmpty)
            const DashboardEmptyState(type: DashboardEmptyType.sinAlertas)
          else
            ...dashboard.alertas.map(
              (alerta) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DashboardAlertaCard(alerta: alerta),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}
