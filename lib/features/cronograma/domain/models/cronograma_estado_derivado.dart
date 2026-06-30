enum CronogramaEstadoDerivado {
  actualizado,
  desactualizado,
  sinDatos,
  error,
  offline,
}

extension CronogramaEstadoDerivadoX on CronogramaEstadoDerivado {
  bool get esValido {
    return switch (this) {
      CronogramaEstadoDerivado.actualizado => true,
      CronogramaEstadoDerivado.desactualizado => true,
      CronogramaEstadoDerivado.offline => true,
      CronogramaEstadoDerivado.sinDatos => false,
      CronogramaEstadoDerivado.error => false,
    };
  }

  bool get requiereSync {
    return switch (this) {
      CronogramaEstadoDerivado.desactualizado => true,
      CronogramaEstadoDerivado.offline => true,
      CronogramaEstadoDerivado.actualizado => false,
      CronogramaEstadoDerivado.sinDatos => false,
      CronogramaEstadoDerivado.error => false,
    };
  }
}
