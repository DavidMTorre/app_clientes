import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/notificacion_model.dart';

class NotificacionCard extends StatelessWidget {
  const NotificacionCard({
    super.key,
    required this.notificacion,
    required this.onTap,
  });

  final NotificacionModel notificacion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fecha = DateFormat('dd/MM/yyyy HH:mm').format(notificacion.fechaEnvio);
    final noLeida = !notificacion.estaLeida;

    return Card(
      color: noLeida
          ? AppColors.santanderRed.withValues(alpha: 0.06)
          : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (noLeida)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 6, right: 12),
                  decoration: const BoxDecoration(
                    color: AppColors.santanderRed,
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notificacion.titulo,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight:
                                noLeida ? FontWeight.bold : FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notificacion.mensaje,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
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
            ],
          ),
        ),
      ),
    );
  }
}
