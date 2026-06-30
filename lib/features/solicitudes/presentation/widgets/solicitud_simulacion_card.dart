import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';

class SolicitudSimulacionCard extends StatelessWidget {
  const SolicitudSimulacionCard({
    super.key,
    required this.cuotaEstimada,
    required this.plazoMeses,
    required this.teaReferencial,
  });

  final double cuotaEstimada;
  final int plazoMeses;
  final double teaReferencial;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'es_PE', symbol: 'S/');

    return Card(
      color: AppColors.santanderRed.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.santanderRed.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Simulación estimada',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.santanderRed,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              currency.format(cuotaEstimada),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.santanderRed,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Cuota mensual aprox. · $plazoMeses meses · TEA ref. ${teaReferencial.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              'La cuota definitiva se confirmará al enviar la solicitud.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.darkGray.withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
