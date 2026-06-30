import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../states/auth_state.dart';

class LoginErrorBanner extends StatelessWidget {
  const LoginErrorBanner({
    super.key,
    required this.state,
  });

  final AuthState state;

  @override
  Widget build(BuildContext context) {
    if (state.estadoUi != AuthUiEstadoDerivado.error) {
      return const SizedBox.shrink();
    }

    final mensaje = state.mensaje ?? 'Ocurrió un error al iniciar sesión';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primaryRed),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.primaryRed,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(
                color: AppColors.primaryRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
