abstract final class SolicitudConstants {
  static const montoMinimo = 500.0;
  static const montoMaximo = 50000.0;
  static const montoDefault = 5000.0;

  static const plazosMeses = [6, 12, 18, 24, 36];
  static const plazoDefault = 12;

  static const garantias = [
    ('sin_garantia', 'Sin garantía'),
    ('hipotecaria', 'Hipotecaria'),
    ('vehicular', 'Vehicular'),
    ('aval', 'Aval'),
  ];

  /// TEA anual (%) usada solo para la simulación local previa al envío.
  static const teaReferencialSimulacion = 24.0;
}
