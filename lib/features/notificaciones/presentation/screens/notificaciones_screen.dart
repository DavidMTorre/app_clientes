import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../states/notificacion_state.dart';
import '../viewmodels/notificacion_viewmodel.dart';
import '../widgets/notificacion_card.dart';
import '../widgets/notificacion_empty_state.dart';
import '../widgets/notificacion_estado_banner.dart';
import '../widgets/notificacion_loading_view.dart';
import '../widgets/notificacion_resumen_header.dart';

class NotificacionesScreen extends ConsumerStatefulWidget {
  const NotificacionesScreen({super.key});

  @override
  ConsumerState<NotificacionesScreen> createState() =>
      _NotificacionesScreenState();
}

class _NotificacionesScreenState extends ConsumerState<NotificacionesScreen> {
  final _scrollController = ScrollController();
  var _cargaSolicitada = false;
  var _registroDispositivoSolicitado = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _solicitarCarga();
      _solicitarRegistroDispositivo();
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

    final notificacionState = ref.read(notificacionViewModelProvider);
    if (notificacionState.notificaciones.isNotEmpty ||
        notificacionState.estadoUi ==
            NotificacionUiEstadoDerivado.cargando) {
      return;
    }

    _cargaSolicitada = true;
    ref.read(notificacionViewModelProvider.notifier).cargar();
  }

  void _solicitarRegistroDispositivo() {
    if (_registroDispositivoSolicitado) {
      return;
    }

    _registroDispositivoSolicitado = true;
    ref.read(notificacionViewModelProvider.notifier).registrarDispositivo();
  }

  @override
  Widget build(BuildContext context) {
    final notificacionState = ref.watch(notificacionViewModelProvider);
    final notificacionVm = ref.read(notificacionViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (notificacionVm.hayNoLeidas)
            IconButton(
              onPressed: notificacionVm.marcarTodasComoLeidas,
              icon: const Icon(Icons.done_all),
              tooltip: 'Marcar todas como leídas',
            ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(
          notificacionState,
          notificacionVm: notificacionVm,
          onRefresh: notificacionVm.refrescar,
        ),
      ),
    );
  }

  Widget _buildBody(
    NotificacionState state, {
    required NotificacionViewModel notificacionVm,
    required Future<void> Function() onRefresh,
  }) {
    if (state.estadoUi == NotificacionUiEstadoDerivado.cargando &&
        state.notificaciones.isEmpty) {
      return const NotificacionLoadingView();
    }

    if (state.notificaciones.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const NotificacionResumenHeader(),
            const SizedBox(height: 16),
            NotificacionEstadoBanner(
              estadoUi: state.estadoUi,
              mensaje: state.mensaje,
            ),
            const SizedBox(height: 16),
            NotificacionEmptyState(
              estadoUi: state.estadoUi,
              online: state.online,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const NotificacionResumenHeader(),
          const SizedBox(height: 16),
          NotificacionEstadoBanner(
            estadoUi: state.estadoUi,
            mensaje: state.mensaje,
          ),
          const SizedBox(height: 16),
          ...state.notificaciones.map(
            (notificacion) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NotificacionCard(
                notificacion: notificacion,
                onTap: () {
                  if (!notificacion.estaLeida) {
                    notificacionVm.marcarComoLeida(notificacion.id);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
