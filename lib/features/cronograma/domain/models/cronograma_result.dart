import 'cronograma_estado_derivado.dart';

class CronogramaResult {
  const CronogramaResult._({
    required this.success,
    required this.mensaje,
    required this.estado,
  });

  final bool success;
  final String mensaje;
  final CronogramaEstadoDerivado estado;

  bool get esExitoso => success;

  factory CronogramaResult.success({
    required String mensaje,
    CronogramaEstadoDerivado estado = CronogramaEstadoDerivado.actualizado,
  }) {
    return CronogramaResult._(
      success: true,
      mensaje: mensaje,
      estado: estado,
    );
  }

  factory CronogramaResult.failure({
    required String mensaje,
    CronogramaEstadoDerivado estado = CronogramaEstadoDerivado.error,
  }) {
    return CronogramaResult._(
      success: false,
      mensaje: mensaje,
      estado: estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CronogramaResult &&
            success == other.success &&
            mensaje == other.mensaje &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(success, mensaje, estado);
}
