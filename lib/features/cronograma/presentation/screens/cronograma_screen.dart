import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../states/cronograma_state.dart';
import '../viewmodels/cronograma_viewmodel.dart';
import '../widgets/cronograma_empty_state.dart';
import '../widgets/cronograma_estado_banner.dart';
import '../widgets/cronograma_loading_view.dart';
import '../widgets/cronograma_resumen_header.dart';
import '../widgets/cuota_card.dart';

class CronogramaScreen extends ConsumerStatefulWidget {
  const CronogramaScreen({super.key});

  @override
  ConsumerState<CronogramaScreen> createState() => _CronogramaScreenState();
}

class _CronogramaScreenState extends ConsumerState<CronogramaScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(cronogramaViewModelProvider.notifier).cargar(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cronogramaViewModelProvider);
    final cronogramaVm = ref.read(cronogramaViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cronograma de pagos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: _buildBody(
          state,
          cronogramaVm: cronogramaVm,
          onRefresh: cronogramaVm.refrescar,
        ),
      ),
    );
  }

  Widget _buildBody(
    CronogramaState state, {
    required CronogramaViewModel cronogramaVm,
    required Future<void> Function() onRefresh,
  }) {
    if (state.estadoUi == CronogramaUiEstadoDerivado.cargando &&
        !cronogramaVm.tieneCronograma) {
      return const CronogramaLoadingView();
    }

    final cuotas = state.resumen?.cuotas ?? [];
    final cuotasOrdenadas = List.of(cuotas)
      ..sort((a, b) => a.numeroCuota.compareTo(b.numeroCuota));

    if (cuotasOrdenadas.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            CronogramaResumenHeader(
              totalCuotas: cronogramaVm.totalCuotas,
              cuotasPagadas: cronogramaVm.cuotasPagadas,
              cuotasPendientes: cronogramaVm.cuotasPendientes,
              porcentajeAvance: cronogramaVm.porcentajeAvance,
            ),
            const SizedBox(height: 16),
            CronogramaEstadoBanner(
              estadoUi: state.estadoUi,
              mensaje: state.mensaje,
            ),
            const SizedBox(height: 16),
            CronogramaEmptyState(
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
          CronogramaResumenHeader(
            totalCuotas: cronogramaVm.totalCuotas,
            cuotasPagadas: cronogramaVm.cuotasPagadas,
            cuotasPendientes: cronogramaVm.cuotasPendientes,
            porcentajeAvance: cronogramaVm.porcentajeAvance,
          ),
          const SizedBox(height: 16),
          CronogramaEstadoBanner(
            estadoUi: state.estadoUi,
            mensaje: state.mensaje,
          ),
          const SizedBox(height: 16),
          Text(
            'Cuotas',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          ...cuotasOrdenadas.map(
            (cuota) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CuotaCard(cuota: cuota),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/cronograma/pagos'),
              icon: const Icon(Icons.receipt_long),
              label: const Text('Ver historial de pagos'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  CronogramaEmptyTipo _emptyTipoFor(CronogramaState state) {
    if (state.estadoUi == CronogramaUiEstadoDerivado.error) {
      return CronogramaEmptyTipo.error;
    }

    if (!state.online &&
        (state.estadoUi == CronogramaUiEstadoDerivado.sinDatos ||
            state.estadoUi == CronogramaUiEstadoDerivado.offline)) {
      return CronogramaEmptyTipo.sinConexionSinCache;
    }

    return CronogramaEmptyTipo.sinCuotas;
  }
}
