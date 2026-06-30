import 'oferta_estado_derivado.dart';

class OfertaResult {
  const OfertaResult._({
    required this.success,
    required this.mensaje,
    required this.estado,
  });

  final bool success;
  final String mensaje;
  final OfertaEstadoDerivado estado;

  bool get esExitoso => success;

  factory OfertaResult.success({
    required String mensaje,
    OfertaEstadoDerivado estado = OfertaEstadoDerivado.actualizado,
  }) {
    return OfertaResult._(
      success: true,
      mensaje: mensaje,
      estado: estado,
    );
  }

  factory OfertaResult.failure({
    required String mensaje,
    OfertaEstadoDerivado estado = OfertaEstadoDerivado.error,
  }) {
    return OfertaResult._(
      success: false,
      mensaje: mensaje,
      estado: estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OfertaResult &&
            success == other.success &&
            mensaje == other.mensaje &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(success, mensaje, estado);
}
