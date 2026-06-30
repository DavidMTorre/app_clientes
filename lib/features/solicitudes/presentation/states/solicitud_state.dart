import '../../domain/models/solicitud_form_data.dart';
import '../../domain/models/solicitud_model.dart';

enum SolicitudUiEstado {
  inicial,
  cargando,
  enviando,
  simulando,
  exito,
  error,
  sesionExpirada,
}

class SolicitudState {
  const SolicitudState({
    required this.uiEstado,
    required this.monto,
    required this.plazoMeses,
    required this.destinoCredito,
    required this.garantia,
    required this.tipoNegocio,
    required this.nombreNegocio,
    required this.conDesgravamen,
    required this.cuotaSimulada,
    required this.mostrarSimulacion,
    required this.solicitudes,
    required this.ultimaSolicitud,
    required this.mensaje,
    required this.cargandoLista,
  });

  final SolicitudUiEstado uiEstado;
  final double monto;
  final int plazoMeses;
  final String destinoCredito;
  final String garantia;
  final String tipoNegocio;
  final String nombreNegocio;
  final bool conDesgravamen;
  final double? cuotaSimulada;
  final bool mostrarSimulacion;
  final List<SolicitudModel> solicitudes;
  final SolicitudModel? ultimaSolicitud;
  final String? mensaje;
  final bool cargandoLista;

  factory SolicitudState.initial() {
    return const SolicitudState(
      uiEstado: SolicitudUiEstado.inicial,
      monto: 5000,
      plazoMeses: 12,
      destinoCredito: '',
      garantia: 'sin_garantia',
      tipoNegocio: '',
      nombreNegocio: '',
      conDesgravamen: false,
      cuotaSimulada: null,
      mostrarSimulacion: false,
      solicitudes: [],
      ultimaSolicitud: null,
      mensaje: null,
      cargandoLista: false,
    );
  }

  SolicitudFormData toFormData() {
    return SolicitudFormData(
      montoSolicitado: monto,
      plazoMeses: plazoMeses,
      destinoCredito: destinoCredito,
      garantia: garantia,
      tipoNegocio: tipoNegocio,
      nombreNegocio: nombreNegocio,
      conDesgravamen: conDesgravamen,
    );
  }

  SolicitudState copyWith({
    SolicitudUiEstado? uiEstado,
    double? monto,
    int? plazoMeses,
    String? destinoCredito,
    String? garantia,
    String? tipoNegocio,
    String? nombreNegocio,
    bool? conDesgravamen,
    double? cuotaSimulada,
    bool? mostrarSimulacion,
    List<SolicitudModel>? solicitudes,
    SolicitudModel? ultimaSolicitud,
    String? mensaje,
    bool? cargandoLista,
    bool clearMensaje = false,
    bool clearCuotaSimulada = false,
    bool clearUltimaSolicitud = false,
  }) {
    return SolicitudState(
      uiEstado: uiEstado ?? this.uiEstado,
      monto: monto ?? this.monto,
      plazoMeses: plazoMeses ?? this.plazoMeses,
      destinoCredito: destinoCredito ?? this.destinoCredito,
      garantia: garantia ?? this.garantia,
      tipoNegocio: tipoNegocio ?? this.tipoNegocio,
      nombreNegocio: nombreNegocio ?? this.nombreNegocio,
      conDesgravamen: conDesgravamen ?? this.conDesgravamen,
      cuotaSimulada:
          clearCuotaSimulada ? null : (cuotaSimulada ?? this.cuotaSimulada),
      mostrarSimulacion: mostrarSimulacion ?? this.mostrarSimulacion,
      solicitudes: solicitudes ?? this.solicitudes,
      ultimaSolicitud: clearUltimaSolicitud
          ? null
          : (ultimaSolicitud ?? this.ultimaSolicitud),
      mensaje: clearMensaje ? null : (mensaje ?? this.mensaje),
      cargandoLista: cargandoLista ?? this.cargandoLista,
    );
  }
}
