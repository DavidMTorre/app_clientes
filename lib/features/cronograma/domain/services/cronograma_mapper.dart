import '../models/cronograma_estado_derivado.dart';

class CronogramaDerivacionInput {
  const CronogramaDerivacionInput({
    required this.online,
    required this.tieneDatos,
    required this.syncExitosa,
    required this.errorSync,
  });

  final bool online;
  final bool tieneDatos;
  final bool syncExitosa;
  final bool errorSync;
}

class CronogramaMapper {
  CronogramaMapper._();

  static CronogramaEstadoDerivado derivarEstado(
    CronogramaDerivacionInput input,
  ) {
    if (input.errorSync) {
      return CronogramaEstadoDerivado.error;
    }

    if (!input.tieneDatos) {
      return CronogramaEstadoDerivado.sinDatos;
    }

    if (!input.online) {
      return CronogramaEstadoDerivado.offline;
    }

    if (!input.syncExitosa) {
      return CronogramaEstadoDerivado.desactualizado;
    }

    return CronogramaEstadoDerivado.actualizado;
  }
}
