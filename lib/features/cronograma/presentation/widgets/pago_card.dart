import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/pago_model.dart';

class PagoCard extends StatelessWidget {
  const PagoCard({
    super.key,
    required this.pago,
  });

  final PagoModel pago;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final fechaPago = DateFormat('dd/MM/yyyy').format(pago.fechaPago);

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
                  fechaPago,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                _EstadoBadge(pago: pago),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
              label: 'Monto pagado',
              value: currency.format(pago.montoPagado),
            ),
            if (pago.canal != null && pago.canal!.isNotEmpty)
              _InfoRow(label: 'Canal', value: pago.canal!),
            if (pago.medioPago != null && pago.medioPago!.isNotEmpty)
              _InfoRow(label: 'Medio de pago', value: pago.medioPago!),
            if (pago.tieneReferenciaExterna)
              _InfoRow(
                label: 'Referencia externa',
                value: pago.referenciaExterna!,
              ),
          ],
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.pago});

  final PagoModel pago;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;

    if (pago.estaConfirmado) {
      label = 'CONFIRMADO';
      color = Colors.green.shade700;
    } else if (pago.estaAnulado) {
      label = 'ANULADO';
      color = AppColors.santanderRed;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Expanded(
            flex: 3,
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
