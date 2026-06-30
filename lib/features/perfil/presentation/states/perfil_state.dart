import '../../domain/models/perfil_estado_derivado.dart';
import '../../domain/models/perfil_resumen_model.dart';

enum PerfilUiEstadoDerivado {
  cargando,
  mostrandoCache,
  sincronizando,
  actualizado,
  offline,
  sinDatos,
  error,
}

class PerfilState {
  const PerfilState({
    required this.isLoading,
    required this.estadoDominio,
    required this.estadoUi,
    required this.resumen,
    required this.mensaje,
    required this.ultimaActualizacion,
    required this.ultimaSincronizacion,
    required this.online,
  });

  final bool isLoading;
  final PerfilEstadoDerivado estadoDominio;
  final PerfilUiEstadoDerivado estadoUi;
  final PerfilResumenModel? resumen;
  final String? mensaje;
  final DateTime? ultimaActualizacion;
  final DateTime? ultimaSincronizacion;
  final bool online;

  factory PerfilState.initial() {
    return const PerfilState(
      isLoading: false,
      estadoDominio: PerfilEstadoDerivado.sinDatos,
      estadoUi: PerfilUiEstadoDerivado.sinDatos,
      resumen: null,
      mensaje: null,
      ultimaActualizacion: null,
      ultimaSincronizacion: null,
      online: true,
    );
  }

  PerfilState copyWith({
    bool? isLoading,
    PerfilEstadoDerivado? estadoDominio,
    PerfilUiEstadoDerivado? estadoUi,
    PerfilResumenModel? resumen,
    String? mensaje,
    DateTime? ultimaActualizacion,
    DateTime? ultimaSincronizacion,
    bool? online,
    bool clearResumen = false,
    bool clearMensaje = false,
    bool clearUltimaActualizacion = false,
    bool clearUltimaSincronizacion = false,
  }) {
    return PerfilState(
      isLoading: isLoading ?? this.isLoading,
      estadoDominio: estadoDominio ?? this.estadoDominio,
      estadoUi: estadoUi ?? this.estadoUi,
      resumen: clearResumen ? null : (resumen ?? this.resumen),
      mensaje: clearMensaje ? null : (mensaje ?? this.mensaje),
      ultimaActualizacion: clearUltimaActualizacion
          ? null
          : (ultimaActualizacion ?? this.ultimaActualizacion),
      ultimaSincronizacion: clearUltimaSincronizacion
          ? null
          : (ultimaSincronizacion ?? this.ultimaSincronizacion),
      online: online ?? this.online,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PerfilState &&
            isLoading == other.isLoading &&
            estadoDominio == other.estadoDominio &&
            estadoUi == other.estadoUi &&
            resumen == other.resumen &&
            mensaje == other.mensaje &&
            ultimaActualizacion == other.ultimaActualizacion &&
            ultimaSincronizacion == other.ultimaSincronizacion &&
            online == other.online;
  }

  @override
  int get hashCode => Object.hash(
        isLoading,
        estadoDominio,
        estadoUi,
        resumen,
        mensaje,
        ultimaActualizacion,
        ultimaSincronizacion,
        online,
      );
}
