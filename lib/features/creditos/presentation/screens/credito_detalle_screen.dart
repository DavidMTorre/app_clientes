import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/credito_detalle_model.dart';
import '../states/credito_state.dart';
import '../viewmodels/credito_viewmodel.dart';
import '../widgets/credito_detalle_card.dart';
import '../widgets/credito_empty_state.dart';
import '../widgets/credito_loading_view.dart';

class CreditoDetalleScreen extends ConsumerStatefulWidget {
  const CreditoDetalleScreen({
    super.key,
    required this.creditoId,
  });

  final String creditoId;

  @override
  ConsumerState<CreditoDetalleScreen> createState() =>
      _CreditoDetalleScreenState();
}

class _CreditoDetalleScreenState extends ConsumerState<CreditoDetalleScreen> {
  var _cargaSolicitada = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _solicitarDetalle());
  }

  void _solicitarDetalle() {
    if (_cargaSolicitada) {
      return;
    }

    _cargaSolicitada = true;
    ref.read(creditoViewModelProvider.notifier).cargarDetalle(widget.creditoId);
  }

  @override
  Widget build(BuildContext context) {
    final creditoState = ref.watch(creditoViewModelProvider);
    final detalle = creditoState.detalleSeleccionado;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del crédito'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.read(creditoViewModelProvider.notifier).limpiarDetalle();
            context.pop();
          },
        ),
      ),
      body: SafeArea(
        child: _buildBody(creditoState, detalle),
      ),
    );
  }

  Widget _buildBody(CreditoState state, CreditoDetalleModel? detalle) {
    if (state.isLoadingDetalle) {
      return const CreditoLoadingView();
    }

    if (detalle == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          CreditoEmptyState(estadoUi: CreditoUiEstadoDerivado.error),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CreditoDetalleCard(detalle: detalle),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.push('/cronograma'),
            icon: const Icon(Icons.calendar_month),
            label: const Text('Ver cronograma'),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
