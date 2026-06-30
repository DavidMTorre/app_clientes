import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/widgets/santander_logo.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        const SantanderLogo(
          iconSize: 72,
          showWordmark: true,
          wordmark: 'Santander',
        ),
        const SizedBox(height: 16),
        Text(
          'Clientes',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.darkGray,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Accede a tus productos financieros',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.darkGray.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
