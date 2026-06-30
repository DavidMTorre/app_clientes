import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../states/perfil_state.dart';
import '../viewmodels/perfil_viewmodel.dart';
import '../widgets/dispositivo_cliente_card.dart';
import '../widgets/perfil_cliente_card.dart';
import '../widgets/perfil_empty_state.dart';
import '../widgets/perfil_estado_banner.dart';
import '../widgets/perfil_loading_view.dart';
import '../widgets/perfil_resumen_header.dart';

class PerfilScreen extends ConsumerStatefulWidget {
  const PerfilScreen({super.key});

  @override
  ConsumerState<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends ConsumerState<PerfilScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(perfilViewModelProvider.notifier).cargar(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(perfilViewModelProvider);
    final perfilVm = ref.read(perfilViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            onPressed: perfilVm.refrescar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refrescar',
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(
          state,
          perfilVm: perfilVm,
          onRefresh: perfilVm.refrescar,
        ),
      ),
    );
  }

  Widget _buildBody(
    PerfilState state, {
    required PerfilViewModel perfilVm,
    required Future<void> Function() onRefresh,
  }) {
    final tieneContenido = perfilVm.tienePerfil || perfilVm.tieneDispositivos;

    if (state.estadoUi == PerfilUiEstadoDerivado.cargando && !tieneContenido) {
      return const PerfilLoadingView();
    }

    if (!tieneContenido) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            PerfilResumenHeader(
              nombreCompleto: _nombreCompleto(perfilVm),
              estadoCliente: _estadoCliente(perfilVm),
              cantidadDispositivos: perfilVm.cantidadDispositivos,
              email: _email(perfilVm),
            ),
            const SizedBox(height: 16),
            PerfilEstadoBanner(
              estadoUi: state.estadoUi,
              mensaje: state.mensaje,
            ),
            const SizedBox(height: 16),
            PerfilEmptyState(
              tipo: _emptyTipoFor(state),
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
          PerfilResumenHeader(
            nombreCompleto: _nombreCompleto(perfilVm),
            estadoCliente: _estadoCliente(perfilVm),
            cantidadDispositivos: perfilVm.cantidadDispositivos,
            email: _email(perfilVm),
          ),
          const SizedBox(height: 16),
          PerfilEstadoBanner(
            estadoUi: state.estadoUi,
            mensaje: state.mensaje,
          ),
          const SizedBox(height: 16),
          if (perfilVm.tienePerfil) ...[
            PerfilClienteCard(perfil: perfilVm.perfil!),
            const SizedBox(height: 16),
          ],
          if (perfilVm.tieneDispositivos) ...[
            Text(
              'Dispositivos registrados',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...perfilVm.dispositivos.map(
              (dispositivo) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DispositivoClienteCard(dispositivo: dispositivo),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _nombreCompleto(PerfilViewModel perfilVm) {
    return perfilVm.perfil?.nombreCompleto ?? '—';
  }

  String _estadoCliente(PerfilViewModel perfilVm) {
    final perfil = perfilVm.perfil;
    if (perfil == null) {
      return '—';
    }

    return perfil.estado.toUpperCase();
  }

  String _email(PerfilViewModel perfilVm) {
    final perfil = perfilVm.perfil;
    if (perfil == null || !perfil.tieneEmail) {
      return '—';
    }

    return perfil.email!;
  }

  PerfilEmptyTipo _emptyTipoFor(PerfilState state) {
    if (state.estadoUi == PerfilUiEstadoDerivado.error) {
      return PerfilEmptyTipo.error;
    }

    if (!state.online &&
        (state.estadoUi == PerfilUiEstadoDerivado.sinDatos ||
            state.estadoUi == PerfilUiEstadoDerivado.offline)) {
      return PerfilEmptyTipo.offlineSinCache;
    }

    return PerfilEmptyTipo.sinDatos;
  }
}
