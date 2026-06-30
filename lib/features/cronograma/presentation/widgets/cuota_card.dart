import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/cuota_model.dart';

class CuotaCard extends StatelessWidget {
  const CuotaCard({
    super.key,
    required this.cuota,
  });

  final CuotaModel cuota;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final fechaVencimiento =
        DateFormat('dd/MM/yyyy').format(cuota.fechaVencimiento);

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
                  'Cuota ${cuota.numeroCuota}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                _EstadoBadge(cuota: cuota),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Vencimiento', value: fechaVencimiento),
            _InfoRow(
              label: 'Monto cuota',
              value: currency.format(cuota.montoCuota),
            ),
            _InfoRow(
              label: 'Monto capital',
              value: currency.format(cuota.montoCapital),
            ),
            _InfoRow(
              label: 'Monto interés',
              value: currency.format(cuota.montoInteres),
            ),
            _InfoRow(
              label: 'Monto mora',
              value: currency.format(cuota.montoMora),
            ),
            if (cuota.saldoCapital != null)
              _InfoRow(
                label: 'Saldo capital',
                value: currency.format(cuota.saldoCapital),
              ),
            if (_mostrarDiasRestantes) ...[
              const SizedBox(height: 4),
              Text(
                _diasRestantesTexto,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cuota.estaVencida
                          ? AppColors.santanderRed
                          : AppColors.darkGray.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool get _mostrarDiasRestantes =>
      cuota.estaPendiente || cuota.estaVencida || cuota.estaParcial;

  String get _diasRestantesTexto {
    final dias = cuota.diasRestantes;
    if (cuota.estaVencida || dias < 0) {
      final diasVencidos = dias.abs();
      return 'Vencida hace $diasVencidos día${diasVencidos == 1 ? '' : 's'}';
    }
    if (dias == 0) {
      return 'Vence hoy';
    }
    return 'Faltan $dias día${dias == 1 ? '' : 's'}';
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.cuota});

  final CuotaModel cuota;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;

    if (cuota.estaPagada) {
      label = 'PAGADA';
      color = Colors.green.shade700;
    } else if (cuota.estaVencida) {
      label = 'VENCIDA';
      color = AppColors.santanderRed;
    } else if (cuota.estaParcial) {
      label = 'PARCIAL';
      color = Colors.orange.shade800;
    } else {
      label = 'PENDIENTE';
      color = AppColors.darkGray;
    }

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
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
