import 'dart:math' as math;

import '../solicitud_constants.dart';

abstract final class SolicitudSimulador {
  static double calcularCuotaEstimada({
    required double monto,
    required int plazoMeses,
    double teaAnual = SolicitudConstants.teaReferencialSimulacion,
  }) {
    if (plazoMeses <= 0 || monto <= 0) {
      return 0;
    }

    final tasaMensual = teaAnual / 100 / 12;
    if (tasaMensual <= 0) {
      return monto / plazoMeses;
    }

    final factor = math.pow(1 + tasaMensual, plazoMeses).toDouble();
    return monto * tasaMensual * factor / (factor - 1);
  }
}
