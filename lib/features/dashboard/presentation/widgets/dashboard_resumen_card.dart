import 'package:flutter/material.dart';

import '../../domain/models/dashboard_resumen_model.dart';

class DashboardResumenCard extends StatelessWidget {
  const DashboardResumenCard({
    super.key,
    required this.dashboard,
  });

  final DashboardResumenModel dashboard;

  @override
  Widget build(BuildContext context) {
    final cliente = dashboard.cliente;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen financiero',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _ResumenRow(
              label: 'Cliente',
              value: cliente?.nombreCompleto ?? '—',
            ),
            _ResumenRow(
              label: 'Estado',
              value: cliente?.estado ?? '—',
            ),
            _ResumenRow(
              label: 'Créditos',
              value: '${dashboard.totalCreditos}',
            ),
            _ResumenRow(
              label: 'Créditos en mora',
              value: '${dashboard.creditosEnMora}',
            ),
            _ResumenRow(
              label: 'Alertas pendientes',
              value: '${dashboard.alertasPendientes}',
            ),
            _ResumenRow(
              label: 'Campañas vigentes',
              value: '${dashboard.campanasActivas}',
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumenRow extends StatelessWidget {
  const _ResumenRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
