enum CreditoEstadoDerivado {
  actualizado,
  desactualizado,
  sinDatos,
  error,
  offline,
}

extension CreditoEstadoDerivadoX on CreditoEstadoDerivado {
  bool get esValido {
    return switch (this) {
      CreditoEstadoDerivado.actualizado => true,
      CreditoEstadoDerivado.desactualizado => true,
      CreditoEstadoDerivado.offline => true,
      CreditoEstadoDerivado.sinDatos => false,
      CreditoEstadoDerivado.error => false,
    };
  }

  bool get requiereSync {
    return switch (this) {
      CreditoEstadoDerivado.desactualizado => true,
      CreditoEstadoDerivado.offline => true,
      CreditoEstadoDerivado.actualizado => false,
      CreditoEstadoDerivado.sinDatos => false,
      CreditoEstadoDerivado.error => false,
    };
  }
}
