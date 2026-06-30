import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class LoginLoadingOverlay extends StatelessWidget {
  const LoginLoadingOverlay({
    super.key,
    required this.isVisible,
  });

  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    return AbsorbPointer(
      absorbing: true,
      child: Container(
        color: AppColors.darkGray.withValues(alpha: 0.35),
        alignment: Alignment.center,
        child: const Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: AppColors.primaryRed,
                ),
                SizedBox(height: 16),
                Text('Procesando...'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
