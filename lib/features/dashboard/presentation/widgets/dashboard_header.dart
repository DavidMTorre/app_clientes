import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/widgets/santander_logo.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../domain/models/dashboard_resumen_model.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({
    super.key,
    required this.dashboard,
    required this.onLogout,
  });

  final DashboardResumenModel? dashboard;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authViewModelProvider);
    final cliente = dashboard?.cliente;
    final nombre = cliente?.nombreCompleto ?? 'Cliente Santander';
    final documento = cliente?.numeroDocumento ?? '—';

    return Card(
      color: AppColors.santanderRed,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SantanderLogo(
                  iconSize: 32,
                  showWordmark: true,
                  inverted: true,
                  wordmark: 'Santander',
                ),
                const Spacer(),
                IconButton(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout, color: AppColors.white),
                  tooltip: 'Cerrar sesión',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _saludo(),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              nombre,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Documento: $documento',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _saludo() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Buenos días';
    }
    if (hour < 19) {
      return 'Buenas tardes';
    }
    return 'Buenas noches';
  }
}
