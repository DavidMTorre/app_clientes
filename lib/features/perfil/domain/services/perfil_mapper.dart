import '../models/perfil_estado_derivado.dart';

class PerfilDerivacionInput {
  const PerfilDerivacionInput({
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

class PerfilMapper {
  PerfilMapper._();

  static PerfilEstadoDerivado derivarEstado(PerfilDerivacionInput input) {
    if (input.errorSync) {
      return PerfilEstadoDerivado.error;
    }

    if (!input.tieneDatos) {
      return PerfilEstadoDerivado.sinDatos;
    }

    if (!input.online) {
      return PerfilEstadoDerivado.offline;
    }

    if (!input.syncExitosa) {
      return PerfilEstadoDerivado.desactualizado;
    }

    return PerfilEstadoDerivado.actualizado;
  }
}
