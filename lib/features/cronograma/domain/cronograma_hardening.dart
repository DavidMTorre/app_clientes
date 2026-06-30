import 'cronograma_constants.dart';
import 'models/cuota_model.dart';
import 'models/pago_model.dart';

abstract final class CronogramaHardening {
  static DateTime calcularCutoffRetencion({DateTime? now}) {
    return (now ?? DateTime.now()).subtract(
      const Duration(days: CronogramaConstants.cacheRetentionDays),
    );
  }

  static List<Map<String, dynamic>> prepararCuotasParaCache(
    List<Map<String, dynamic>> cuotas,
  ) {
    return limitarCuotas(deduplicarCuotasPorId(cuotas));
  }

  static List<Map<String, dynamic>> prepararPagosParaCache(
    List<Map<String, dynamic>> pagos,
  ) {
    return limitarPagos(deduplicarPagosPorId(pagos));
  }

  static List<Map<String, dynamic>> deduplicarCuotasPorId(
    List<Map<String, dynamic>> cuotas,
  ) {
    final seen = <String>{};
    final result = <Map<String, dynamic>>[];

    for (final cuota in cuotas) {
      final id = cuota['id'] as String?;
      if (id == null) {
        result.add(cuota);
        continue;
      }

      if (seen.add(id)) {
        result.add(cuota);
      }
    }

    return result;
  }

  static List<Map<String, dynamic>> deduplicarPagosPorId(
    List<Map<String, dynamic>> pagos,
  ) {
    final seen = <String>{};
    final result = <Map<String, dynamic>>[];

    for (final pago in pagos) {
      final id = pago['id'] as String?;
      if (id == null) {
        result.add(pago);
        continue;
      }

      if (seen.add(id)) {
        result.add(pago);
      }
    }

    return result;
  }

  static List<Map<String, dynamic>> limitarCuotas(
    List<Map<String, dynamic>> cuotas,
  ) {
    if (cuotas.length <= CronogramaConstants.maxVisibleCuotas) {
      return cuotas;
    }

    return cuotas
        .take(CronogramaConstants.maxVisibleCuotas)
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> limitarPagos(
    List<Map<String, dynamic>> pagos,
  ) {
    if (pagos.length <= CronogramaConstants.maxVisiblePagos) {
      return pagos;
    }

    return pagos
        .take(CronogramaConstants.maxVisiblePagos)
        .toList(growable: false);
  }

  static List<CuotaModel> limitarCuotasModel(List<CuotaModel> cuotas) {
    if (cuotas.length <= CronogramaConstants.maxVisibleCuotas) {
      return cuotas;
    }

    return cuotas
        .take(CronogramaConstants.maxVisibleCuotas)
        .toList(growable: false);
  }

  static List<PagoModel> limitarPagosModel(List<PagoModel> pagos) {
    if (pagos.length <= CronogramaConstants.maxVisiblePagos) {
      return pagos;
    }

    return pagos
        .take(CronogramaConstants.maxVisiblePagos)
        .toList(growable: false);
  }
}
