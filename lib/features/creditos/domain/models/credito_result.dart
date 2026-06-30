import 'credito_estado_derivado.dart';

class CreditoResult {
  const CreditoResult._({
    required this.success,
    required this.mensaje,
    required this.estado,
  });

  final bool success;
  final String mensaje;
  final CreditoEstadoDerivado estado;

  bool get esExitoso => success;

  factory CreditoResult.success({
    required String mensaje,
    CreditoEstadoDerivado estado = CreditoEstadoDerivado.actualizado,
  }) {
    return CreditoResult._(
      success: true,
      mensaje: mensaje,
      estado: estado,
    );
  }

  factory CreditoResult.failure({
    required String mensaje,
    CreditoEstadoDerivado estado = CreditoEstadoDerivado.error,
  }) {
    return CreditoResult._(
      success: false,
      mensaje: mensaje,
      estado: estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CreditoResult &&
            success == other.success &&
            mensaje == other.mensaje &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(success, mensaje, estado);
}
