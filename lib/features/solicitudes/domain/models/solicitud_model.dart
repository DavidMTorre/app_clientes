import 'solicitud_estado_derivado.dart';

class SolicitudModel {
  const SolicitudModel({
    required this.id,
    required this.numeroExpediente,
    required this.montoSolicitado,
    required this.plazoMeses,
    this.teaReferencial,
    this.cuotaEstimada,
    required this.estado,
    required this.estadoDerivado,
    this.destinoCredito,
    this.garantia,
    this.fechaCreacion,
  });

  final String id;
  final String numeroExpediente;
  final double montoSolicitado;
  final int plazoMeses;
  final double? teaReferencial;
  final double? cuotaEstimada;
  final String estado;
  final SolicitudEstadoDerivado estadoDerivado;
  final String? destinoCredito;
  final String? garantia;
  final DateTime? fechaCreacion;

  String get estadoEtiqueta => switch (estadoDerivado) {
        SolicitudEstadoDerivado.enviado => 'Enviado',
        SolicitudEstadoDerivado.recibidoComite => 'Recibido comité',
        SolicitudEstadoDerivado.enEvaluacion => 'En evaluación',
        SolicitudEstadoDerivado.aprobado => 'Aprobado',
        SolicitudEstadoDerivado.rechazado => 'Rechazado',
        SolicitudEstadoDerivado.desembolsado => 'Desembolsado',
        SolicitudEstadoDerivado.desconocido => estado,
      };
}
