import '../../domain/models/dashboard_estado_derivado.dart';
import '../../domain/models/dashboard_resumen_model.dart';

enum DashboardUiEstadoDerivado {
  cargando,
  mostrandoCache,
  sincronizando,
  actualizado,
  offline,
  sinDatos,
  error,
}

class DashboardState {
  const DashboardState({
    required this.isLoading,
    required this.estadoDominio,
    required this.estadoUi,
    required this.dashboard,
    required this.mensaje,
    required this.ultimaActualizacion,
    required this.online,
  });

  final bool isLoading;
  final DashboardEstadoDerivado estadoDominio;
  final DashboardUiEstadoDerivado estadoUi;
  final DashboardResumenModel? dashboard;
  final String? mensaje;
  final DateTime? ultimaActualizacion;
  final bool online;

  factory DashboardState.initial() {
    return const DashboardState(
      isLoading: false,
      estadoDominio: DashboardEstadoDerivado.sinDatos,
      estadoUi: DashboardUiEstadoDerivado.sinDatos,
      dashboard: null,
      mensaje: null,
      ultimaActualizacion: null,
      online: true,
    );
  }

  DashboardState copyWith({
    bool? isLoading,
    DashboardEstadoDerivado? estadoDominio,
    DashboardUiEstadoDerivado? estadoUi,
    DashboardResumenModel? dashboard,
    String? mensaje,
    DateTime? ultimaActualizacion,
    bool? online,
    bool clearDashboard = false,
    bool clearMensaje = false,
    bool clearUltimaActualizacion = false,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      estadoDominio: estadoDominio ?? this.estadoDominio,
      estadoUi: estadoUi ?? this.estadoUi,
      dashboard: clearDashboard ? null : (dashboard ?? this.dashboard),
      mensaje: clearMensaje ? null : (mensaje ?? this.mensaje),
      ultimaActualizacion: clearUltimaActualizacion
          ? null
          : (ultimaActualizacion ?? this.ultimaActualizacion),
      online: online ?? this.online,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DashboardState &&
            isLoading == other.isLoading &&
            estadoDominio == other.estadoDominio &&
            estadoUi == other.estadoUi &&
            dashboard == other.dashboard &&
            mensaje == other.mensaje &&
            ultimaActualizacion == other.ultimaActualizacion &&
            online == other.online;
  }

  @override
  int get hashCode => Object.hash(
        isLoading,
        estadoDominio,
        estadoUi,
        dashboard,
        mensaje,
        ultimaActualizacion,
        online,
      );
}
