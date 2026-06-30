import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../viewmodels/cronograma_viewmodel.dart';
import '../widgets/cronograma_empty_state.dart';
import '../widgets/pago_card.dart';

class HistorialPagosScreen extends ConsumerWidget {
  const HistorialPagosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cronogramaViewModelProvider);
    final pagosOrdenados = List.of(state.pagos)
      ..sort((a, b) => b.fechaPago.compareTo(a.fechaPago));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de pagos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: pagosOrdenados.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  CronogramaEmptyState(
                    tipo: CronogramaEmptyTipo.sinHistorial,
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: pagosOrdenados.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return PagoCard(pago: pagosOrdenados[index]);
                },
              ),
      ),
    );
  }
}
