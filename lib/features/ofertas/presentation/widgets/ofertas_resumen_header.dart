import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class OfertasResumenHeader extends StatelessWidget {
  const OfertasResumenHeader({
    super.key,
    required this.totalOfertas,
    required this.totalCreditosPreaprobados,
  });

  final int totalOfertas;
  final int totalCreditosPreaprobados;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.santanderRed,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_offer, color: AppColors.white),
                const SizedBox(width: 8),
                Text(
                  'Ofertas para ti',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KpiRow(
              label: 'Total ofertas',
              value: '$totalOfertas',
            ),
            _KpiRow(
              label: 'Total preaprobados',
              value: '$totalCreditosPreaprobados',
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
