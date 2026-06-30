enum PerfilEstadoDerivado {
  actualizado,
  desactualizado,
  sinDatos,
  error,
  offline,
}

extension PerfilEstadoDerivadoX on PerfilEstadoDerivado {
  bool get esValido {
    return switch (this) {
      PerfilEstadoDerivado.actualizado => true,
      PerfilEstadoDerivado.desactualizado => true,
      PerfilEstadoDerivado.offline => true,
      PerfilEstadoDerivado.sinDatos => false,
      PerfilEstadoDerivado.error => false,
    };
  }

  bool get requiereSync {
    return switch (this) {
      PerfilEstadoDerivado.desactualizado => true,
      PerfilEstadoDerivado.offline => true,
      PerfilEstadoDerivado.actualizado => false,
      PerfilEstadoDerivado.sinDatos => false,
      PerfilEstadoDerivado.error => false,
    };
  }
}
