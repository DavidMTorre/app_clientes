import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

enum PerfilEmptyTipo {
  sinDatos,
  error,
  offlineSinCache,
}

class PerfilEmptyState extends StatelessWidget {
  const PerfilEmptyState({
    super.key,
    required this.tipo,
  });

  final PerfilEmptyTipo tipo;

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

  _EmptyConfig _configFor(PerfilEmptyTipo tipo) {
    return switch (tipo) {
      PerfilEmptyTipo.error => const _EmptyConfig(
          icon: Icons.error_outline,
          title: 'Error',
          message: 'No fue posible obtener tu perfil.',
        ),
      PerfilEmptyTipo.offlineSinCache => const _EmptyConfig(
          icon: Icons.wifi_off,
          title: 'Sin conexión',
          message: 'Sin conexión y sin datos almacenados.',
        ),
      PerfilEmptyTipo.sinDatos => const _EmptyConfig(
          icon: Icons.person_outline,
          title: 'Sin perfil',
          message: 'No hay información de perfil disponible.',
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
