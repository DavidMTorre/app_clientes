import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../viewmodels/notificacion_viewmodel.dart';

class NotificacionResumenHeader extends ConsumerWidget {
  const NotificacionResumenHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(notificacionViewModelProvider);
    final vm = ref.read(notificacionViewModelProvider.notifier);

    return Card(
      color: AppColors.santanderRed,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications, color: AppColors.white),
                const SizedBox(width: 8),
                Text(
                  'Bandeja de notificaciones',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KpiRow(label: 'Total', value: '${vm.cantidadTotal}'),
            _KpiRow(label: 'Leídas', value: '${vm.cantidadLeidas}'),
            _KpiRow(label: 'No leídas', value: '${vm.cantidadNoLeidas}'),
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
