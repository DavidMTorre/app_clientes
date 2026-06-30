import 'dashboard_estado_derivado.dart';

class DashboardResult {
  const DashboardResult._({
    required this.success,
    required this.mensaje,
    required this.estado,
  });

  final bool success;
  final String mensaje;
  final DashboardEstadoDerivado estado;

  bool get esExitoso => success;

  factory DashboardResult.success({
    required String mensaje,
    DashboardEstadoDerivado estado = DashboardEstadoDerivado.actualizado,
  }) {
    return DashboardResult._(
      success: true,
      mensaje: mensaje,
      estado: estado,
    );
  }

  factory DashboardResult.failure({
    required String mensaje,
    DashboardEstadoDerivado estado = DashboardEstadoDerivado.error,
  }) {
    return DashboardResult._(
      success: false,
      mensaje: mensaje,
      estado: estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DashboardResult &&
            success == other.success &&
            mensaje == other.mensaje &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(success, mensaje, estado);
}
