import 'solicitud_model.dart';

enum SolicitudErrorTipo {
  ninguno,
  validacion,
  noAutenticado,
  red,
  servidor,
}

class SolicitudResult {
  const SolicitudResult._({
    required this.isSuccess,
    required this.mensaje,
    required this.errorTipo,
    this.solicitud,
    this.solicitudes,
  });

  final bool isSuccess;
  final String mensaje;
  final SolicitudErrorTipo errorTipo;
  final SolicitudModel? solicitud;
  final List<SolicitudModel>? solicitudes;

  factory SolicitudResult.success({
    required String mensaje,
    SolicitudModel? solicitud,
    List<SolicitudModel>? solicitudes,
  }) {
    return SolicitudResult._(
      isSuccess: true,
      mensaje: mensaje,
      errorTipo: SolicitudErrorTipo.ninguno,
      solicitud: solicitud,
      solicitudes: solicitudes,
    );
  }

  factory SolicitudResult.failure({
    required String mensaje,
    SolicitudErrorTipo errorTipo = SolicitudErrorTipo.servidor,
  }) {
    return SolicitudResult._(
      isSuccess: false,
      mensaje: mensaje,
      errorTipo: errorTipo,
    );
  }
}
