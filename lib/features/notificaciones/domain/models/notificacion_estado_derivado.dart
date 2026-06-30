enum NotificacionEstadoDerivado {
  actualizado,
  desactualizado,
  sinDatos,
  error,
  offline,
}

extension NotificacionEstadoDerivadoX on NotificacionEstadoDerivado {
  bool get esValido {
    return switch (this) {
      NotificacionEstadoDerivado.actualizado => true,
      NotificacionEstadoDerivado.desactualizado => true,
      NotificacionEstadoDerivado.offline => true,
      NotificacionEstadoDerivado.sinDatos => false,
      NotificacionEstadoDerivado.error => false,
    };
  }

  bool get requiereSync {
    return switch (this) {
      NotificacionEstadoDerivado.desactualizado => true,
      NotificacionEstadoDerivado.offline => true,
      NotificacionEstadoDerivado.actualizado => false,
      NotificacionEstadoDerivado.sinDatos => false,
      NotificacionEstadoDerivado.error => false,
    };
  }
}
