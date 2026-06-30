import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

enum CronogramaEmptyTipo {
  sinCuotas,
  sinHistorial,
  error,
  sinConexionSinCache,
}

class CronogramaEmptyState extends StatelessWidget {
  const CronogramaEmptyState({
    super.key,
    required this.tipo,
  });

  final CronogramaEmptyTipo tipo;

  @override
  Widget build(BuildContext context) {
    final config = _configFor(tipo);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              config.icon,
              size: 40,
              color: AppColors.darkGray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              config.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              config.message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.darkGray.withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  _EmptyConfig _configFor(CronogramaEmptyTipo tipo) {
    return switch (tipo) {
      CronogramaEmptyTipo.error => const _EmptyConfig(
          icon: Icons.error_outline,
          title: 'Error',
          message: 'No se pudo obtener información del cronograma.',
        ),
      CronogramaEmptyTipo.sinConexionSinCache => const _EmptyConfig(
          icon: Icons.wifi_off,
          title: 'Sin conexión',
          message:
              'Conéctate a internet para sincronizar tu cronograma de pagos.',
        ),
      CronogramaEmptyTipo.sinHistorial => const _EmptyConfig(
          icon: Icons.receipt_long_outlined,
          title: 'Sin historial',
          message: 'Aún no tienes pagos registrados.',
        ),
      CronogramaEmptyTipo.sinCuotas => const _EmptyConfig(
          icon: Icons.calendar_month_outlined,
          title: 'Sin cuotas',
          message: 'Aún no tienes cuotas registradas en tu cronograma.',
        ),
    };
  }
}

class _EmptyConfig {
  const _EmptyConfig({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;
}
