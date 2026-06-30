import '../models/oferta_estado_derivado.dart';

class OfertaDerivacionInput {
  const OfertaDerivacionInput({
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

class OfertaMapper {
  OfertaMapper._();

  static OfertaEstadoDerivado derivarEstado(OfertaDerivacionInput input) {
    if (input.errorSync) {
      return OfertaEstadoDerivado.error;
    }

    if (!input.tieneDatos) {
      return OfertaEstadoDerivado.sinDatos;
    }

    if (!input.online) {
      return OfertaEstadoDerivado.offline;
    }

    if (!input.syncExitosa) {
      return OfertaEstadoDerivado.desactualizado;
    }

    return OfertaEstadoDerivado.actualizado;
  }
}
