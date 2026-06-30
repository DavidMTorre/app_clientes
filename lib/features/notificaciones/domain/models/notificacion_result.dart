import 'notificacion_estado_derivado.dart';

class NotificacionResult {
  const NotificacionResult._({
    required this.success,
    required this.mensaje,
    required this.estado,
  });

  final bool success;
  final String mensaje;
  final NotificacionEstadoDerivado estado;

  bool get esExitoso => success;

  factory NotificacionResult.success({
    required String mensaje,
    NotificacionEstadoDerivado estado = NotificacionEstadoDerivado.actualizado,
  }) {
    return NotificacionResult._(
      success: true,
      mensaje: mensaje,
      estado: estado,
    );
  }

  factory NotificacionResult.failure({
    required String mensaje,
    NotificacionEstadoDerivado estado = NotificacionEstadoDerivado.error,
  }) {
    return NotificacionResult._(
      success: false,
      mensaje: mensaje,
      estado: estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NotificacionResult &&
            success == other.success &&
            mensaje == other.mensaje &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(success, mensaje, estado);
}
