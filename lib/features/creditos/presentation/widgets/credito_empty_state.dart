import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../states/credito_state.dart';

class CreditoEmptyState extends StatelessWidget {
  const CreditoEmptyState({
    super.key,
    required this.estadoUi,
  });

  final CreditoUiEstadoDerivado estadoUi;

  @override
  Widget build(BuildContext context) {
    final config = _configFor(estadoUi);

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

  _EmptyConfig _configFor(CreditoUiEstadoDerivado estado) {
    return switch (estado) {
      CreditoUiEstadoDerivado.error => const _EmptyConfig(
          icon: Icons.error_outline,
          title: 'Error',
          message: 'No se pudo obtener información.',
        ),
      CreditoUiEstadoDerivado.sinDatos ||
      CreditoUiEstadoDerivado.cargando ||
      CreditoUiEstadoDerivado.mostrandoCache ||
      CreditoUiEstadoDerivado.sincronizando ||
      CreditoUiEstadoDerivado.actualizado ||
      CreditoUiEstadoDerivado.offline =>
        const _EmptyConfig(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Sin créditos',
          message: 'Aún no tienes créditos registrados.',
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
