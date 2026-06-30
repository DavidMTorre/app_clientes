import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/dashboard_campana_model.dart';

class DashboardCampanaCard extends StatelessWidget {
  const DashboardCampanaCard({
    super.key,
    required this.campana,
  });

  final DashboardCampanaModel campana;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final fechaVencimiento = campana.fechaVencimiento != null
        ? DateFormat('dd/MM/yyyy').format(campana.fechaVencimiento!)
        : '—';
    final monto = campana.montoOfertado != null
        ? currency.format(campana.montoOfertado)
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
                    campana.tipo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                _CampanaEstadoBadge(campana: campana),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Monto ofertado', value: monto),
            _InfoRow(label: 'Vencimiento', value: fechaVencimiento),
          ],
        ),
      ),
    );
  }
}

class _CampanaEstadoBadge extends StatelessWidget {
  const _CampanaEstadoBadge({required this.campana});

  final DashboardCampanaModel campana;

  @override
  Widget build(BuildContext context) {
    final label = campana.gestionada
        ? 'Gestionada'
        : (campana.vigente ? 'Vigente' : 'No vigente');
    final color = campana.vigente && !campana.gestionada
        ? AppColors.santanderRed
        : AppColors.darkGray;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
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
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
