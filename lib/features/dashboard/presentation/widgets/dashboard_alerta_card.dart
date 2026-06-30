import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/dashboard_alerta_model.dart';

class DashboardAlertaCard extends StatelessWidget {
  const DashboardAlertaCard({
    super.key,
    required this.alerta,
  });

  final DashboardAlertaModel alerta;

  @override
  Widget build(BuildContext context) {
    final fecha = DateFormat('dd/MM/yyyy HH:mm').format(alerta.fechaCreacion);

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
                    alerta.tipoAlerta,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                _AlertaEstadoBadge(leida: alerta.leida),
              ],
            ),
            const SizedBox(height: 8),
            Text(alerta.mensaje),
            const SizedBox(height: 8),
            Text(
              fecha,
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

class _AlertaEstadoBadge extends StatelessWidget {
  const _AlertaEstadoBadge({required this.leida});

  final bool leida;

  @override
  Widget build(BuildContext context) {
    final label = leida ? 'Leída' : 'Pendiente';
    final color = leida ? AppColors.darkGray : AppColors.santanderRed;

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
