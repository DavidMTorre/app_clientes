enum DashboardEstadoDerivado {
  cargando,
  actualizado,
  desactualizado,
  sinDatos,
  error,
  offline,
}

extension DashboardEstadoDerivadoX on DashboardEstadoDerivado {
  bool get esValido {
    return switch (this) {
      DashboardEstadoDerivado.actualizado => true,
      DashboardEstadoDerivado.desactualizado => true,
      DashboardEstadoDerivado.offline => true,
      DashboardEstadoDerivado.cargando => false,
      DashboardEstadoDerivado.sinDatos => false,
      DashboardEstadoDerivado.error => false,
    };
  }

  bool get requiereSync {
    return switch (this) {
      DashboardEstadoDerivado.desactualizado => true,
      DashboardEstadoDerivado.offline => true,
      DashboardEstadoDerivado.cargando => false,
      DashboardEstadoDerivado.actualizado => false,
      DashboardEstadoDerivado.sinDatos => false,
      DashboardEstadoDerivado.error => false,
    };
  }
}
