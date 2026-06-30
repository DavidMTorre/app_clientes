class SolicitudFormData {
  const SolicitudFormData({
    required this.montoSolicitado,
    required this.plazoMeses,
    required this.destinoCredito,
    required this.garantia,
    required this.tipoNegocio,
    required this.nombreNegocio,
    required this.conDesgravamen,
  });

  final double montoSolicitado;
  final int plazoMeses;
  final String destinoCredito;
  final String garantia;
  final String tipoNegocio;
  final String nombreNegocio;
  final bool conDesgravamen;

  Map<String, dynamic> toJsonBody() {
    return {
      'monto_solicitado': montoSolicitado.round().toString(),
      'plazo_meses': plazoMeses,
      'destino_credito': destinoCredito.trim(),
      'garantia': garantia,
      'tipo_negocio': tipoNegocio.trim(),
      'nombre_negocio': nombreNegocio.trim(),
      'con_desgravamen': conDesgravamen,
    };
  }
}
