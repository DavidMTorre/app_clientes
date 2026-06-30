import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/dashboard_credito_model.dart';

class DashboardCreditoCard extends StatelessWidget {
  const DashboardCreditoCard({
    super.key,
    required this.credito,
  });

  final DashboardCreditoModel credito;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final fechaVencimiento = credito.fechaVencimiento != null
        ? DateFormat('dd/MM/yyyy').format(credito.fechaVencimiento!)
        : '—';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    credito.numeroCredito,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                _EstadoBadge(enMora: credito.estaEnMora),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              credito.producto,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            _InfoRow(
              label: 'Saldo actual',
              value: currency.format(credito.saldoActual),
            ),
            _InfoRow(
              label: 'Días mora',
              value: '${credito.diasMora}',
            ),
            _InfoRow(
              label: 'Vencimiento',
              value: fechaVencimiento,
            ),
          ],
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.enMora});

  final bool enMora;

  @override
  Widget build(BuildContext context) {
    final color = enMora ? AppColors.santanderRed : Colors.green.shade700;
    final label = enMora ? 'EN MORA' : 'AL DÍA';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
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
