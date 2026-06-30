enum OfertaEstadoDerivado {
  actualizado,
  desactualizado,
  sinDatos,
  error,
  offline,
}

extension OfertaEstadoDerivadoX on OfertaEstadoDerivado {
  bool get esValido {
    return switch (this) {
      OfertaEstadoDerivado.actualizado => true,
      OfertaEstadoDerivado.desactualizado => true,
      OfertaEstadoDerivado.offline => true,
      OfertaEstadoDerivado.sinDatos => false,
      OfertaEstadoDerivado.error => false,
    };
  }

  bool get requiereSync {
    return switch (this) {
      OfertaEstadoDerivado.desactualizado => true,
      OfertaEstadoDerivado.offline => true,
      OfertaEstadoDerivado.actualizado => false,
      OfertaEstadoDerivado.sinDatos => false,
      OfertaEstadoDerivado.error => false,
    };
  }
}
