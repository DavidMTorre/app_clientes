import '../models/credito_estado_derivado.dart';

class CreditoDerivacionInput {
  const CreditoDerivacionInput({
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

class CreditoMapper {
  CreditoMapper._();

  static CreditoEstadoDerivado derivarEstado(CreditoDerivacionInput input) {
    if (input.errorSync) {
      return CreditoEstadoDerivado.error;
    }

    if (!input.tieneDatos) {
      return CreditoEstadoDerivado.sinDatos;
    }

    if (!input.online) {
      return CreditoEstadoDerivado.offline;
    }

    if (!input.syncExitosa) {
      return CreditoEstadoDerivado.desactualizado;
    }

    return CreditoEstadoDerivado.actualizado;
  }
}
