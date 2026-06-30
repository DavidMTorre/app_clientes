import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../states/oferta_state.dart';
import '../viewmodels/oferta_viewmodel.dart';
import '../widgets/credito_preaprobado_card.dart';
import '../widgets/oferta_card.dart';
import '../widgets/oferta_estado_banner.dart';
import '../widgets/ofertas_empty_state.dart';
import '../widgets/ofertas_loading_view.dart';
import '../widgets/ofertas_resumen_header.dart';

class OfertasScreen extends ConsumerStatefulWidget {
  const OfertasScreen({super.key});

  @override
  ConsumerState<OfertasScreen> createState() => _OfertasScreenState();
}

class _OfertasScreenState extends ConsumerState<OfertasScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(ofertaViewModelProvider.notifier).cargar(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ofertaViewModelProvider);
    final ofertaVm = ref.read(ofertaViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ofertas para ti'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            onPressed: ofertaVm.refrescar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refrescar',
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(
          state,
          ofertaVm: ofertaVm,
          onRefresh: ofertaVm.refrescar,
        ),
      ),
    );
  }

  Widget _buildBody(
    OfertaState state, {
    required OfertaViewModel ofertaVm,
    required Future<void> Function() onRefresh,
  }) {
    final ofertas = state.resumen?.ofertas ?? [];
    final preaprobados = state.resumen?.creditosPreaprobados ?? [];
    final tieneContenido = ofertas.isNotEmpty || preaprobados.isNotEmpty;

    if (state.estadoUi == OfertaUiEstadoDerivado.cargando && !tieneContenido) {
      return const OfertasLoadingView();
    }

    if (!tieneContenido) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            OfertasResumenHeader(
              totalOfertas: ofertaVm.totalOfertas,
              totalCreditosPreaprobados: ofertaVm.totalCreditosPreaprobados,
            ),
            const SizedBox(height: 16),
            OfertaEstadoBanner(
              estadoUi: state.estadoUi,
              mensaje: state.mensaje,
            ),
            const SizedBox(height: 16),
            OfertasEmptyState(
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
          OfertasResumenHeader(
            totalOfertas: ofertaVm.totalOfertas,
            totalCreditosPreaprobados: ofertaVm.totalCreditosPreaprobados,
          ),
          const SizedBox(height: 16),
          OfertaEstadoBanner(
            estadoUi: state.estadoUi,
            mensaje: state.mensaje,
          ),
          const SizedBox(height: 16),
          if (ofertas.isNotEmpty) ...[
            Text(
              'Campañas activas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...ofertas.map(
              (oferta) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OfertaCard(oferta: oferta),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (preaprobados.isNotEmpty) ...[
            Text(
              'Créditos preaprobados',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...preaprobados.map(
              (credito) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CreditoPreaprobadoCard(credito: credito),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  OfertasEmptyTipo _emptyTipoFor(OfertaState state) {
    if (state.estadoUi == OfertaUiEstadoDerivado.error) {
      return OfertasEmptyTipo.error;
    }

    if (!state.online &&
        (state.estadoUi == OfertaUiEstadoDerivado.sinDatos ||
            state.estadoUi == OfertaUiEstadoDerivado.offline)) {
      return OfertasEmptyTipo.offlineSinCache;
    }

    return OfertasEmptyTipo.sinDatos;
  }
}
