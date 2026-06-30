import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/credito_model.dart';

class CreditoResumenHeader extends StatelessWidget {
  const CreditoResumenHeader({
    super.key,
    required this.creditos,
  });

  final List<CreditoModel> creditos;

  @override
  Widget build(BuildContext context) {
    final creditosActivos =
        creditos.where((credito) => !credito.estaCancelado).length;
    final creditosEnMora =
        creditos.where((credito) => credito.estaEnMora).length;
    final saldoTotal = creditos
        .where((credito) => !credito.estaCancelado)
        .fold<double>(0, (sum, credito) => sum + credito.saldoActual);
    final montoVencidoTotal =
        creditos.fold<double>(0, (sum, credito) => sum + credito.montoVencido);

    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);

    return Card(
      color: AppColors.santanderRed,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_wallet, color: AppColors.white),
                const SizedBox(width: 8),
                Text(
                  'Mis créditos',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KpiRow(
              label: 'Créditos activos',
              value: '$creditosActivos',
            ),
            _KpiRow(
              label: 'Créditos en mora',
              value: '$creditosEnMora',
            ),
            _KpiRow(
              label: 'Saldo total',
              value: currency.format(saldoTotal),
            ),
            _KpiRow(
              label: 'Monto vencido total',
              value: currency.format(montoVencidoTotal),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({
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
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.9),
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
