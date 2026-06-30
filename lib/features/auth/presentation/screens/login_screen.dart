import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../states/auth_state.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/login_error_banner.dart';
import '../widgets/login_form.dart';
import '../widgets/login_header.dart';
import '../widgets/login_loading_overlay.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);
    final authViewModel = ref.read(authViewModelProvider.notifier);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LoginHeader(),
                      const SizedBox(height: 32),
                      _LoginStatusBanner(state: authState),
                      if (_hasStatusBanner(authState)) const SizedBox(height: 16),
                      LoginErrorBanner(state: authState),
                      if (authState.estadoUi == AuthUiEstadoDerivado.error)
                        const SizedBox(height: 16),
                      LoginForm(
                        isLoading: authState.isLoading,
                        onSubmit: ({
                          required String usuario,
                          required String password,
                          required bool recordarme,
                        }) {
                          return authViewModel.login(
                            usuario: usuario,
                            password: password,
                            recordarme: recordarme,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          LoginLoadingOverlay(isVisible: authState.isLoading),
        ],
      ),
    );
  }

  bool _hasStatusBanner(AuthState state) {
    return state.estadoUi == AuthUiEstadoDerivado.offline ||
        state.estadoUi == AuthUiEstadoDerivado.bloqueado ||
        state.estadoUi == AuthUiEstadoDerivado.sesionExpirada ||
        state.estadoUi == AuthUiEstadoDerivado.error;
  }
}

class _LoginStatusBanner extends StatelessWidget {
  const _LoginStatusBanner({required this.state});

  final AuthState state;

  @override
  Widget build(BuildContext context) {
    final config = switch (state.estadoUi) {
      AuthUiEstadoDerivado.offline => _BannerConfig(
          icon: Icons.wifi_off,
          message: state.mensaje ??
              'Sin conexión. Puedes iniciar sesión cuando recuperes internet.',
          backgroundColor: AppColors.darkGray.withValues(alpha: 0.08),
          borderColor: AppColors.darkGray,
          textColor: AppColors.darkGray,
        ),
      AuthUiEstadoDerivado.bloqueado => _BannerConfig(
          icon: Icons.block,
          message: state.mensaje ?? 'Usuario bloqueado. Contacte a su agencia.',
          backgroundColor: AppColors.primaryRed.withValues(alpha: 0.08),
          borderColor: AppColors.primaryRed,
          textColor: AppColors.primaryRed,
        ),
      AuthUiEstadoDerivado.sesionExpirada => _BannerConfig(
          icon: Icons.timer_off_outlined,
          message: state.mensaje ??
              'Su sesión ha expirado. Inicie sesión nuevamente.',
          backgroundColor: AppColors.darkGray.withValues(alpha: 0.08),
          borderColor: AppColors.darkGray,
          textColor: AppColors.darkGray,
        ),
      _ => null,
    };

    if (config == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: config.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(config.icon, color: config.textColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              config.message,
              style: TextStyle(
                color: config.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerConfig {
  const _BannerConfig({
    required this.icon,
    required this.message,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });

  final IconData icon;
  final String message;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
}
