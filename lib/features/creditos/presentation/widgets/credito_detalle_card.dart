import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/credito_detalle_model.dart';

class CreditoDetalleCard extends StatelessWidget {
  const CreditoDetalleCard({
    super.key,
    required this.detalle,
  });

  final CreditoDetalleModel detalle;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final dateFormat = DateFormat('dd/MM/yyyy');
    final fechaDesembolso = detalle.fechaDesembolso != null
        ? dateFormat.format(detalle.fechaDesembolso!)
        : '—';
    final fechaVencimiento = detalle.fechaVencimiento != null
        ? dateFormat.format(detalle.fechaVencimiento!)
        : '—';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    detalle.numeroCredito,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                _EstadoBadge(detalle: detalle),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              detalle.producto,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _SectionTitle(title: 'Información general'),
            const SizedBox(height: 8),
            _DetailRow(label: 'Estado', value: detalle.estado),
            _DetailRow(
              label: 'Monto desembolsado',
              value: currency.format(detalle.montoDesembolsado),
            ),
            _DetailRow(
              label: 'Saldo actual',
              value: currency.format(detalle.saldoActual),
            ),
            _DetailRow(
              label: 'TEA',
              value: '${detalle.tea.toStringAsFixed(2)}%',
            ),
            _DetailRow(label: 'Plazo', value: '${detalle.plazoMeses} meses'),
            _DetailRow(label: 'Tipo cuota', value: detalle.tipoCuota),
            _DetailRow(label: 'Garantía', value: detalle.garantia),
            const SizedBox(height: 16),
            _SectionTitle(title: 'Fechas'),
            const SizedBox(height: 8),
            _DetailRow(label: 'Fecha desembolso', value: fechaDesembolso),
            _DetailRow(label: 'Fecha vencimiento', value: fechaVencimiento),
            const SizedBox(height: 16),
            _SectionTitle(title: 'Pagos y mora'),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Cuotas pagadas',
              value: '${detalle.cuotasPagadas} / ${detalle.cuotasTotal}',
            ),
            _DetailRow(
              label: 'Porcentaje pagado',
              value: '${detalle.porcentajePagado.toStringAsFixed(1)}%',
            ),
            _DetailRow(label: 'Días mora', value: '${detalle.diasMora}'),
            _DetailRow(
              label: 'Monto vencido',
              value: currency.format(detalle.montoVencido),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.santanderRed,
          ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.detalle});

  final CreditoDetalleModel detalle;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;

    if (detalle.estaCancelado) {
      label = 'CANCELADO';
      color = AppColors.darkGray;
    } else if (detalle.estaEnMora) {
      label = 'EN MORA';
      color = AppColors.santanderRed;
    } else {
      label = 'AL DÍA';
      color = Colors.green.shade700;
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.darkGray.withValues(alpha: 0.8),
                  ),
            ),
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
