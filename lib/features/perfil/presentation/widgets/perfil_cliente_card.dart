import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/models/perfil_cliente_model.dart';

class PerfilClienteCard extends StatelessWidget {
  const PerfilClienteCard({
    super.key,
    required this.perfil,
  });

  final PerfilClienteModel perfil;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
    final dateFormat = DateFormat('dd/MM/yyyy');

    final documento = '${perfil.tipoDocumento} ${perfil.numeroDocumento}';
    final fechaNacimiento = perfil.fechaNacimiento != null
        ? dateFormat.format(perfil.fechaNacimiento!)
        : '—';
    final ingresos = perfil.ingresosEstimados != null
        ? currency.format(perfil.ingresosEstimados)
        : '—';
    final deudaSbs = perfil.deudaTotalSbs != null
        ? currency.format(perfil.deudaTotalSbs)
        : '—';
    final negocio = _formatNegocio();
    final listaNegra = perfil.estaEnListaNegra
        ? (perfil.motivoListaNegra?.trim().isNotEmpty == true
            ? 'Sí (${perfil.motivoListaNegra})'
            : 'Sí')
        : 'No';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Datos del cliente',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Documento', value: documento),
            _InfoRow(label: 'Fecha nacimiento', value: fechaNacimiento),
            _InfoRow(
              label: 'Teléfono',
              value: perfil.tieneTelefono ? perfil.telefono! : '—',
            ),
            _InfoRow(
              label: 'Email',
              value: perfil.tieneEmail ? perfil.email! : '—',
            ),
            _InfoRow(
              label: 'Dirección',
              value: perfil.tieneDireccion ? perfil.direccion! : '—',
            ),
            _InfoRow(label: 'Estado civil', value: perfil.estadoCivil ?? '—'),
            _InfoRow(
              label: 'Grado instrucción',
              value: perfil.gradoInstruccion ?? '—',
            ),
            _InfoRow(
              label: 'Actividad económica',
              value: perfil.actividadEconomica ?? '—',
            ),
            _InfoRow(label: 'Negocio', value: negocio),
            _InfoRow(label: 'Ingresos estimados', value: ingresos),
            _InfoRow(
              label: 'Calificación SBS',
              value: perfil.calificacionSbs ?? '—',
            ),
            _InfoRow(label: 'Deuda SBS', value: deudaSbs),
            _InfoRow(
              label: 'Estado',
              value: perfil.estado.toUpperCase(),
            ),
            _InfoRow(label: 'Lista negra', value: listaNegra),
          ],
        ),
      ),
    );
  }

  String _formatNegocio() {
    if (!perfil.tieneNegocio) {
      return '—';
    }

    final partes = <String>[];
    if (perfil.tipoNegocio?.trim().isNotEmpty == true) {
      partes.add(perfil.tipoNegocio!.trim());
    }
    if (perfil.nombreNegocio?.trim().isNotEmpty == true) {
      partes.add(perfil.nombreNegocio!.trim());
    }

    return partes.join(' · ');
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
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 12),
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
