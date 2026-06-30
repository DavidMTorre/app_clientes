import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/oferta_constants.dart';
import '../states/oferta_state.dart';

class OfertaEstadoBanner extends StatefulWidget {
  const OfertaEstadoBanner({
    super.key,
    required this.estadoUi,
    this.mensaje,
  });

  final OfertaUiEstadoDerivado estadoUi;
  final String? mensaje;

  @override
  State<OfertaEstadoBanner> createState() => _OfertaEstadoBannerState();
}

class _OfertaEstadoBannerState extends State<OfertaEstadoBanner> {
  Timer? _hideTimer;
  var _visible = true;

  @override
  void initState() {
    super.initState();
    _scheduleAutoHide();
  }

  @override
  void didUpdateWidget(covariant OfertaEstadoBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.estadoUi != widget.estadoUi) {
      _visible = true;
      _scheduleAutoHide();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoHide() {
    _hideTimer?.cancel();

    if (widget.estadoUi != OfertaUiEstadoDerivado.actualizado) {
      return;
    }

    _hideTimer = Timer(
      Duration(seconds: OfertaConstants.estadoBannerDurationSeconds),
      () {
        if (mounted) {
          setState(() {
            _visible = false;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) {
      return const SizedBox.shrink();
    }

    final config = _configFor(widget.estadoUi);
    if (config == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: config.borderColor),
      ),
      child: Row(
        children: [
          if (config.showProgress)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(config.icon, color: config.textColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.mensaje ?? config.message,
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

  _BannerConfig? _configFor(OfertaUiEstadoDerivado estado) {
    return switch (estado) {
      OfertaUiEstadoDerivado.offline => _BannerConfig(
          icon: Icons.wifi_off,
          message: 'Modo offline. Mostrando datos almacenados.',
          backgroundColor: AppColors.darkGray.withValues(alpha: 0.08),
          borderColor: AppColors.darkGray.withValues(alpha: 0.3),
          textColor: AppColors.darkGray,
        ),
      OfertaUiEstadoDerivado.mostrandoCache => _BannerConfig(
          icon: Icons.cached,
          message: 'Mostrando información en cache.',
          backgroundColor: AppColors.darkGray.withValues(alpha: 0.08),
          borderColor: AppColors.darkGray.withValues(alpha: 0.3),
          textColor: AppColors.darkGray,
        ),
      OfertaUiEstadoDerivado.sincronizando => _BannerConfig(
          icon: Icons.sync,
          message: 'Sincronizando ofertas...',
          backgroundColor: AppColors.santanderRed.withValues(alpha: 0.08),
          borderColor: AppColors.santanderRed.withValues(alpha: 0.3),
          textColor: AppColors.santanderRed,
          showProgress: true,
        ),
      OfertaUiEstadoDerivado.error => _BannerConfig(
          icon: Icons.error_outline,
          message: 'Error al sincronizar ofertas.',
          backgroundColor: AppColors.santanderRed.withValues(alpha: 0.08),
          borderColor: AppColors.santanderRed,
          textColor: AppColors.santanderRed,
        ),
      OfertaUiEstadoDerivado.actualizado => _BannerConfig(
          icon: Icons.check_circle_outline,
          message: 'Ofertas actualizadas.',
          backgroundColor: Colors.green.withValues(alpha: 0.08),
          borderColor: Colors.green.withValues(alpha: 0.3),
          textColor: Colors.green.shade700,
        ),
      OfertaUiEstadoDerivado.cargando ||
      OfertaUiEstadoDerivado.sinDatos =>
        null,
    };
  }
}

class _BannerConfig {
  const _BannerConfig({
    required this.icon,
    required this.message,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    this.showProgress = false,
  });

  final IconData icon;
  final String message;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final bool showProgress;
}
