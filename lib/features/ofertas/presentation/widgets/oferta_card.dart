import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/oferta_model.dart';

class OfertaCard extends StatelessWidget {
  const OfertaCard({
    super.key,
    required this.oferta,
  });

  final OfertaModel oferta;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final monto = oferta.montoOfertado != null
        ? currency.format(oferta.montoOfertado)
        : '—';
    final fechaVencimiento = oferta.fechaVencimiento != null
        ? DateFormat('dd/MM/yyyy').format(oferta.fechaVencimiento!)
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
                Text(
                  'Oferta Comercial',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                _EstadoBadge(vigente: oferta.vigente),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Tipo', value: oferta.tipo),
            _InfoRow(label: 'Monto ofertado', value: monto),
            _InfoRow(label: 'Vencimiento', value: fechaVencimiento),
          ],
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.vigente});

  final bool vigente;

  @override
  Widget build(BuildContext context) {
    final label = vigente ? 'VIGENTE' : 'VENCIDA';
    final color = vigente ? Colors.green.shade700 : AppColors.santanderRed;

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
