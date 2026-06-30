import '../../domain/models/notificacion_estado_derivado.dart';
import '../../domain/models/notificacion_model.dart';

enum NotificacionUiEstadoDerivado {
  cargando,
  mostrandoCache,
  sincronizando,
  actualizado,
  offline,
  sinDatos,
  error,
}

class NotificacionState {
  const NotificacionState({
    required this.isLoading,
    required this.isRegistrandoDispositivo,
    required this.estadoDominio,
    required this.estadoUi,
    required this.notificaciones,
    required this.mensaje,
    required this.ultimaActualizacion,
    required this.online,
    required this.ultimaSincronizacion,
  });

  final bool isLoading;
  final bool isRegistrandoDispositivo;
  final NotificacionEstadoDerivado estadoDominio;
  final NotificacionUiEstadoDerivado estadoUi;
  final List<NotificacionModel> notificaciones;
  final String? mensaje;
  final DateTime? ultimaActualizacion;
  final bool online;
  final DateTime? ultimaSincronizacion;

  factory NotificacionState.initial() {
    return const NotificacionState(
      isLoading: false,
      isRegistrandoDispositivo: false,
      estadoDominio: NotificacionEstadoDerivado.sinDatos,
      estadoUi: NotificacionUiEstadoDerivado.sinDatos,
      notificaciones: [],
      mensaje: null,
      ultimaActualizacion: null,
      online: true,
      ultimaSincronizacion: null,
    );
  }

  NotificacionState copyWith({
    bool? isLoading,
    bool? isRegistrandoDispositivo,
    NotificacionEstadoDerivado? estadoDominio,
    NotificacionUiEstadoDerivado? estadoUi,
    List<NotificacionModel>? notificaciones,
    String? mensaje,
    DateTime? ultimaActualizacion,
    bool? online,
    DateTime? ultimaSincronizacion,
    bool clearMensaje = false,
    bool clearUltimaActualizacion = false,
    bool clearUltimaSincronizacion = false,
  }) {
    return NotificacionState(
      isLoading: isLoading ?? this.isLoading,
      isRegistrandoDispositivo:
          isRegistrandoDispositivo ?? this.isRegistrandoDispositivo,
      estadoDominio: estadoDominio ?? this.estadoDominio,
      estadoUi: estadoUi ?? this.estadoUi,
      notificaciones: notificaciones ?? this.notificaciones,
      mensaje: clearMensaje ? null : (mensaje ?? this.mensaje),
      ultimaActualizacion: clearUltimaActualizacion
          ? null
          : (ultimaActualizacion ?? this.ultimaActualizacion),
      online: online ?? this.online,
      ultimaSincronizacion: clearUltimaSincronizacion
          ? null
          : (ultimaSincronizacion ?? this.ultimaSincronizacion),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NotificacionState &&
            isLoading == other.isLoading &&
            isRegistrandoDispositivo == other.isRegistrandoDispositivo &&
            estadoDominio == other.estadoDominio &&
            estadoUi == other.estadoUi &&
            _listEquals(notificaciones, other.notificaciones) &&
            mensaje == other.mensaje &&
            ultimaActualizacion == other.ultimaActualizacion &&
            online == other.online &&
            ultimaSincronizacion == other.ultimaSincronizacion;
  }

  @override
  int get hashCode => Object.hash(
        isLoading,
        isRegistrandoDispositivo,
        estadoDominio,
        estadoUi,
        Object.hashAll(notificaciones),
        mensaje,
        ultimaActualizacion,
        online,
        ultimaSincronizacion,
      );

  static bool _listEquals(
    List<NotificacionModel> a,
    List<NotificacionModel> b,
  ) {
    if (a.length != b.length) {
      return false;
    }

    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }

    return true;
  }
}
