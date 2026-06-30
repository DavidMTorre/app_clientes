import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/dispositivo_cliente_model.dart';

class DispositivoClienteCard extends StatelessWidget {
  const DispositivoClienteCard({
    super.key,
    required this.dispositivo,
  });

  final DispositivoClienteModel dispositivo;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final plataforma = _formatPlataforma();
    final token = _truncateToken(dispositivo.tokenFcm);
    final fechaRegistro = dateFormat.format(dispositivo.createdAt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dispositivo',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                _EstadoBadge(activo: dispositivo.estaActivo),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Plataforma', value: plataforma),
            _InfoRow(label: 'Token FCM', value: token),
            _InfoRow(
              label: 'Estado',
              value: dispositivo.estaActivo ? 'Activo' : 'Inactivo',
            ),
            _InfoRow(label: 'Fecha registro', value: fechaRegistro),
          ],
        ),
      ),
    );
  }

  String _formatPlataforma() {
    if (dispositivo.esAndroid) {
      return 'Android';
    }

    if (dispositivo.esIOS) {
      return 'iOS';
    }

    final plataforma = dispositivo.plataforma?.trim();
    if (plataforma == null || plataforma.isEmpty) {
      return '—';
    }

    return plataforma.toUpperCase();
  }

  String _truncateToken(String token) {
    if (token.length <= 16) {
      return token;
    }

    return '${token.substring(0, 8)}...${token.substring(token.length - 4)}';
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.activo});

  final bool activo;

  @override
  Widget build(BuildContext context) {
    final label = activo ? 'ACTIVO' : 'INACTIVO';
    final color = activo ? Colors.green.shade700 : AppColors.santanderRed;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
