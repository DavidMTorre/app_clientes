import '../models/notificacion_estado_derivado.dart';

class NotificacionDerivacionInput {
  const NotificacionDerivacionInput({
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

class NotificacionMapper {
  NotificacionMapper._();

  static NotificacionEstadoDerivado derivarEstado(
    NotificacionDerivacionInput input,
  ) {
    if (input.errorSync) {
      return NotificacionEstadoDerivado.error;
    }

    if (!input.tieneDatos) {
      return NotificacionEstadoDerivado.sinDatos;
    }

    if (!input.online) {
      return NotificacionEstadoDerivado.offline;
    }

    if (!input.syncExitosa) {
      return NotificacionEstadoDerivado.desactualizado;
    }

    return NotificacionEstadoDerivado.actualizado;
  }
}
