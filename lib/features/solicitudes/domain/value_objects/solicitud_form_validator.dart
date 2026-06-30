import '../solicitud_constants.dart';

abstract final class SolicitudFormValidator {
  static String? validarMonto(double monto) {
    if (monto < SolicitudConstants.montoMinimo) {
      return 'El monto mínimo es S/ ${SolicitudConstants.montoMinimo.toInt()}';
    }
    if (monto > SolicitudConstants.montoMaximo) {
      return 'El monto máximo es S/ ${SolicitudConstants.montoMaximo.toInt()}';
    }
    return null;
  }

  static String? validarTexto(
    String value, {
    required String nombreCampo,
    int minLength = 3,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '$nombreCampo es obligatorio';
    }
    if (trimmed.length < minLength) {
      return '$nombreCampo debe tener al menos $minLength caracteres';
    }
    return null;
  }

  static String? validarFormulario({
    required double monto,
    required String destinoCredito,
    required String tipoNegocio,
    required String nombreNegocio,
  }) {
    return validarMonto(monto) ??
        validarTexto(destinoCredito, nombreCampo: 'El destino del crédito') ??
        validarTexto(tipoNegocio, nombreCampo: 'El tipo de negocio') ??
        validarTexto(nombreNegocio, nombreCampo: 'El nombre del negocio');
  }
}
