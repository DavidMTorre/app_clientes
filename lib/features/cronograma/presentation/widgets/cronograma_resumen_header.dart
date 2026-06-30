import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';

class CronogramaResumenHeader extends StatelessWidget {
  const CronogramaResumenHeader({
    super.key,
    required this.totalCuotas,
    required this.cuotasPagadas,
    required this.cuotasPendientes,
    required this.porcentajeAvance,
  });

  final int totalCuotas;
  final int cuotasPagadas;
  final int cuotasPendientes;
  final double porcentajeAvance;

  @override
  Widget build(BuildContext context) {
    final porcentaje = NumberFormat('#0.0').format(porcentajeAvance);

    return Card(
      color: AppColors.santanderRed,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_month, color: AppColors.white),
                const SizedBox(width: 8),
                Text(
                  'Cronograma de pagos',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KpiRow(
              label: 'Total cuotas',
              value: '$totalCuotas',
            ),
            _KpiRow(
              label: 'Cuotas pagadas',
              value: '$cuotasPagadas',
            ),
            _KpiRow(
              label: 'Cuotas pendientes',
              value: '$cuotasPendientes',
            ),
            _KpiRow(
              label: 'Porcentaje avance',
              value: '$porcentaje%',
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
