import '../models/solicitud_estado_derivado.dart';

abstract final class SolicitudMapper {
  static SolicitudEstadoDerivado derivarEstado(String? estadoRaw) {
    final estado = (estadoRaw ?? '').toLowerCase().trim();

    return switch (estado) {
      'enviado' => SolicitudEstadoDerivado.enviado,
      'recibido_comite' || 'recibido comité' || 'recibido_comité' =>
        SolicitudEstadoDerivado.recibidoComite,
      'en_evaluacion' || 'en evaluación' || 'en_evaluación' =>
        SolicitudEstadoDerivado.enEvaluacion,
      'aprobado' => SolicitudEstadoDerivado.aprobado,
      'rechazado' => SolicitudEstadoDerivado.rechazado,
      'desembolsado' => SolicitudEstadoDerivado.desembolsado,
      _ => SolicitudEstadoDerivado.desconocido,
    };
  }
}
