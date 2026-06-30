import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/credito_preaprobado_model.dart';

class CreditoPreaprobadoCard extends StatelessWidget {
  const CreditoPreaprobadoCard({
    super.key,
    required this.credito,
  });

  final CreditoPreaprobadoModel credito;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final tea = credito.teaReferencial != null
        ? '${NumberFormat('#0.00').format(credito.teaReferencial)}%'
        : '—';
    final plazo = credito.plazoSugeridoMeses != null
        ? '${credito.plazoSugeridoMeses} meses'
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
                  'Crédito preaprobado',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                _EstadoBadge(disponible: credito.estaDisponible),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
              label: 'Monto máximo',
              value: currency.format(credito.montoMaximo),
            ),
            _InfoRow(label: 'Plazo sugerido', value: plazo),
            _InfoRow(label: 'TEA referencial', value: tea),
            _InfoRow(
              label: 'Score confianza',
              value: '${credito.scoreConfianza}',
            ),
            _InfoRow(label: 'Segmento', value: credito.segmento),
          ],
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.disponible});

  final bool disponible;

  @override
  Widget build(BuildContext context) {
    final label = disponible ? 'DISPONIBLE' : 'VENCIDO';
    final color = disponible ? Colors.green.shade700 : AppColors.santanderRed;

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
