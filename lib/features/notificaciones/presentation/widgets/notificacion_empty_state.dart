import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../states/notificacion_state.dart';

class NotificacionEmptyState extends StatelessWidget {
  const NotificacionEmptyState({
    super.key,
    required this.estadoUi,
    required this.online,
  });

  final NotificacionUiEstadoDerivado estadoUi;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final config = _configFor(estadoUi, online);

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

  _EmptyConfig _configFor(NotificacionUiEstadoDerivado estado, bool online) {
    if (estado == NotificacionUiEstadoDerivado.error) {
      return const _EmptyConfig(
        icon: Icons.error_outline,
        title: 'Error',
        message: 'No se pudo obtener información.',
      );
    }

    if (!online &&
        (estado == NotificacionUiEstadoDerivado.sinDatos ||
            estado == NotificacionUiEstadoDerivado.offline)) {
      return const _EmptyConfig(
        icon: Icons.wifi_off,
        title: 'Sin conexión',
        message: 'Conéctate a internet para sincronizar tus notificaciones.',
      );
    }

    return const _EmptyConfig(
      icon: Icons.notifications_none_outlined,
      title: 'Sin notificaciones',
      message: 'Aún no tienes notificaciones registradas.',
    );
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
