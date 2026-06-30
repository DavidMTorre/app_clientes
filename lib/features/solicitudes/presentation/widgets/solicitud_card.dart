import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/models/solicitud_model.dart';
import 'solicitud_estado_chip.dart';

class SolicitudCard extends StatelessWidget {
  const SolicitudCard({super.key, required this.solicitud});

  final SolicitudModel solicitud;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'es_PE', symbol: 'S/');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Expediente ${solicitud.numeroExpediente}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                SolicitudEstadoChip(
                  etiqueta: solicitud.estadoEtiqueta,
                  estadoDerivado: solicitud.estadoDerivado,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Row(label: 'Monto', value: currency.format(solicitud.montoSolicitado)),
            _Row(label: 'Plazo', value: '${solicitud.plazoMeses} meses'),
            if (solicitud.cuotaEstimada != null)
              _Row(
                label: 'Cuota estimada',
                value: currency.format(solicitud.cuotaEstimada),
              ),
            if (solicitud.destinoCredito != null &&
                solicitud.destinoCredito!.isNotEmpty)
              _Row(label: 'Destino', value: solicitud.destinoCredito!),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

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
