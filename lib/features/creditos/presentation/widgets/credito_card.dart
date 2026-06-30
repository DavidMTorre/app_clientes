import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/credito_model.dart';

class CreditoCard extends StatelessWidget {
  const CreditoCard({
    super.key,
    required this.credito,
  });

  final CreditoModel credito;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final fechaVencimiento = credito.fechaVencimiento != null
        ? DateFormat('dd/MM/yyyy').format(credito.fechaVencimiento!)
        : '—';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/creditos/${credito.id}'),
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
                      credito.numeroCredito,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  _EstadoBadge(credito: credito),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                credito.producto,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                label: 'Saldo actual',
                value: currency.format(credito.saldoActual),
              ),
              _InfoRow(
                label: 'Cuotas pagadas',
                value: '${credito.cuotasPagadas} / ${credito.cuotasTotal}',
              ),
              _InfoRow(
                label: 'Vencimiento',
                value: fechaVencimiento,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.credito});

  final CreditoModel credito;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;

    if (credito.estaCancelado) {
      label = 'CANCELADO';
      color = AppColors.darkGray;
    } else if (credito.estaEnMora) {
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
