import '../../domain/models/cronograma_estado_derivado.dart';
import '../../domain/models/cronograma_resumen_model.dart';
import '../../domain/models/pago_model.dart';

enum CronogramaUiEstadoDerivado {
  cargando,
  mostrandoCache,
  sincronizando,
  actualizado,
  offline,
  sinDatos,
  error,
}

class CronogramaState {
  const CronogramaState({
    required this.isLoading,
    required this.estadoDominio,
    required this.estadoUi,
    required this.resumen,
    required this.pagos,
    required this.mensaje,
    required this.ultimaActualizacion,
    required this.online,
    required this.ultimaSincronizacion,
  });

  final bool isLoading;
  final CronogramaEstadoDerivado estadoDominio;
  final CronogramaUiEstadoDerivado estadoUi;
  final CronogramaResumenModel? resumen;
  final List<PagoModel> pagos;
  final String? mensaje;
  final DateTime? ultimaActualizacion;
  final bool online;
  final DateTime? ultimaSincronizacion;

  factory CronogramaState.initial() {
    return const CronogramaState(
      isLoading: false,
      estadoDominio: CronogramaEstadoDerivado.sinDatos,
      estadoUi: CronogramaUiEstadoDerivado.sinDatos,
      resumen: null,
      pagos: [],
      mensaje: null,
      ultimaActualizacion: null,
      online: true,
      ultimaSincronizacion: null,
    );
  }

  CronogramaState copyWith({
    bool? isLoading,
    CronogramaEstadoDerivado? estadoDominio,
    CronogramaUiEstadoDerivado? estadoUi,
    CronogramaResumenModel? resumen,
    List<PagoModel>? pagos,
    String? mensaje,
    DateTime? ultimaActualizacion,
    bool? online,
    DateTime? ultimaSincronizacion,
    bool clearResumen = false,
    bool clearMensaje = false,
    bool clearUltimaActualizacion = false,
    bool clearUltimaSincronizacion = false,
  }) {
    return CronogramaState(
      isLoading: isLoading ?? this.isLoading,
      estadoDominio: estadoDominio ?? this.estadoDominio,
      estadoUi: estadoUi ?? this.estadoUi,
      resumen: clearResumen ? null : (resumen ?? this.resumen),
      pagos: pagos ?? this.pagos,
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
        other is CronogramaState &&
            isLoading == other.isLoading &&
            estadoDominio == other.estadoDominio &&
            estadoUi == other.estadoUi &&
            resumen == other.resumen &&
            _listEquals(pagos, other.pagos) &&
            mensaje == other.mensaje &&
            ultimaActualizacion == other.ultimaActualizacion &&
            online == other.online &&
            ultimaSincronizacion == other.ultimaSincronizacion;
  }

  @override
  int get hashCode => Object.hash(
        isLoading,
        estadoDominio,
        estadoUi,
        resumen,
        Object.hashAll(pagos),
        mensaje,
        ultimaActualizacion,
        online,
        ultimaSincronizacion,
      );

  static bool _listEquals(List<PagoModel> a, List<PagoModel> b) {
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
