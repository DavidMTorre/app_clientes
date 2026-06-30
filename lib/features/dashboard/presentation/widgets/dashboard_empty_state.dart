import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

enum DashboardEmptyType {
  sinDatos,
  sinCreditos,
  sinCampanas,
  sinAlertas,
  sinConexion,
}

class DashboardEmptyState extends StatelessWidget {
  const DashboardEmptyState({
    super.key,
    required this.type,
  });

  final DashboardEmptyType type;

  @override
  Widget build(BuildContext context) {
    final config = _configFor(type);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(config.icon, size: 40, color: AppColors.darkGray.withValues(alpha: 0.5)),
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

  _EmptyConfig _configFor(DashboardEmptyType type) {
    return switch (type) {
      DashboardEmptyType.sinDatos => const _EmptyConfig(
          icon: Icons.dashboard_outlined,
          title: 'Sin información disponible',
          message: 'No hay datos del dashboard para mostrar.',
        ),
      DashboardEmptyType.sinCreditos => const _EmptyConfig(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Sin créditos',
          message: 'No tienes créditos activos registrados.',
        ),
      DashboardEmptyType.sinCampanas => const _EmptyConfig(
          icon: Icons.campaign_outlined,
          title: 'Sin campañas',
          message: 'No hay campañas disponibles en este momento.',
        ),
      DashboardEmptyType.sinAlertas => const _EmptyConfig(
          icon: Icons.notifications_none_outlined,
          title: 'Sin alertas',
          message: 'No tienes alertas pendientes.',
        ),
      DashboardEmptyType.sinConexion => const _EmptyConfig(
          icon: Icons.wifi_off,
          title: 'Sin conexión',
          message: 'Conéctate a internet para sincronizar tu dashboard.',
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
