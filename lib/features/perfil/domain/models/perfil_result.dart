import 'perfil_estado_derivado.dart';

class PerfilResult {
  const PerfilResult._({
    required this.success,
    required this.mensaje,
    required this.estado,
  });

  final bool success;
  final String mensaje;
  final PerfilEstadoDerivado estado;

  bool get esExitoso => success;

  factory PerfilResult.success({
    required String mensaje,
    PerfilEstadoDerivado estado = PerfilEstadoDerivado.actualizado,
  }) {
    return PerfilResult._(
      success: true,
      mensaje: mensaje,
      estado: estado,
    );
  }

  factory PerfilResult.failure({
    required String mensaje,
    PerfilEstadoDerivado estado = PerfilEstadoDerivado.error,
  }) {
    return PerfilResult._(
      success: false,
      mensaje: mensaje,
      estado: estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PerfilResult &&
            success == other.success &&
            mensaje == other.mensaje &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(success, mensaje, estado);
}
