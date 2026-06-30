import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class PerfilResumenHeader extends StatelessWidget {
  const PerfilResumenHeader({
    super.key,
    required this.nombreCompleto,
    required this.estadoCliente,
    required this.cantidadDispositivos,
    required this.email,
  });

  final String nombreCompleto;
  final String estadoCliente;
  final int cantidadDispositivos;
  final String email;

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
                const Icon(Icons.person, color: AppColors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nombreCompleto,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KpiRow(
              label: 'Estado del cliente',
              value: estadoCliente,
            ),
            _KpiRow(
              label: 'Dispositivos registrados',
              value: '$cantidadDispositivos',
            ),
            _KpiRow(
              label: 'Email',
              value: email,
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
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
