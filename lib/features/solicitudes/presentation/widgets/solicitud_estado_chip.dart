import 'package:flutter/material.dart';

import '../../domain/models/solicitud_estado_derivado.dart';

abstract final class SolicitudEstadoUi {
  static Color color(SolicitudEstadoDerivado estado) {
    return switch (estado) {
      SolicitudEstadoDerivado.enviado => const Color(0xFF1565C0),
      SolicitudEstadoDerivado.recibidoComite => const Color(0xFF6A1B9A),
      SolicitudEstadoDerivado.enEvaluacion => const Color(0xFFF57C00),
      SolicitudEstadoDerivado.aprobado => const Color(0xFF2E7D32),
      SolicitudEstadoDerivado.rechazado => const Color(0xFFC62828),
      SolicitudEstadoDerivado.desembolsado => const Color(0xFF00695C),
      SolicitudEstadoDerivado.desconocido => const Color(0xFF616161),
    };
  }

  static Color background(SolicitudEstadoDerivado estado) {
    return color(estado).withValues(alpha: 0.12);
  }
}

class SolicitudEstadoChip extends StatelessWidget {
  const SolicitudEstadoChip({
    super.key,
    required this.etiqueta,
    required this.estadoDerivado,
  });

  final String etiqueta;
  final SolicitudEstadoDerivado estadoDerivado;

  @override
  Widget build(BuildContext context) {
    final color = SolicitudEstadoUi.color(estadoDerivado);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: SolicitudEstadoUi.background(estadoDerivado),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        etiqueta,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
