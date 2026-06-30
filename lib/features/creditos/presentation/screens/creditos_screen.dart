import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../states/credito_state.dart';
import '../viewmodels/credito_viewmodel.dart';
import '../widgets/credito_card.dart';
import '../widgets/credito_empty_state.dart';
import '../widgets/credito_estado_banner.dart';
import '../widgets/credito_loading_view.dart';
import '../widgets/credito_resumen_header.dart';

class CreditosScreen extends ConsumerStatefulWidget {
  const CreditosScreen({super.key});

  @override
  ConsumerState<CreditosScreen> createState() => _CreditosScreenState();
}

class _CreditosScreenState extends ConsumerState<CreditosScreen> {
  final _scrollController = ScrollController();
  var _cargaSolicitada = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _solicitarCarga());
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

    final creditoState = ref.read(creditoViewModelProvider);
    if (creditoState.creditos.isNotEmpty ||
        creditoState.estadoUi == CreditoUiEstadoDerivado.cargando) {
      return;
    }

    _cargaSolicitada = true;
    ref.read(creditoViewModelProvider.notifier).cargar();
  }

  @override
  Widget build(BuildContext context) {
    final creditoState = ref.watch(creditoViewModelProvider);
    final creditoVm = ref.read(creditoViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Créditos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: _buildBody(
          creditoState,
          onRefresh: creditoVm.refrescar,
        ),
      ),
    );
  }

  Widget _buildBody(
    CreditoState state, {
    required Future<void> Function() onRefresh,
  }) {
    if (state.estadoUi == CreditoUiEstadoDerivado.cargando &&
        state.creditos.isEmpty) {
      return const CreditoLoadingView();
    }

    if (state.creditos.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            CreditoResumenHeader(creditos: state.creditos),
            const SizedBox(height: 16),
            CreditoEstadoBanner(
              estadoUi: state.estadoUi,
              mensaje: state.mensaje,
            ),
            const SizedBox(height: 16),
            CreditoEmptyState(estadoUi: state.estadoUi),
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
          CreditoResumenHeader(creditos: state.creditos),
          const SizedBox(height: 16),
          CreditoEstadoBanner(
            estadoUi: state.estadoUi,
            mensaje: state.mensaje,
          ),
          const SizedBox(height: 16),
          ...state.creditos.map(
            (credito) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CreditoCard(credito: credito),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
