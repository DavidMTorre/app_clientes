import 'package:flutter_riverpod/legacy.dart';

import '../../data/providers/solicitud_repository_provider.dart';
import '../../domain/models/solicitud_result.dart';
import '../../domain/services/solicitud_repository.dart';
import '../../domain/services/solicitud_simulador.dart';
import '../../domain/value_objects/solicitud_form_validator.dart';
import '../states/solicitud_state.dart';

class SolicitudViewModel extends StateNotifier<SolicitudState> {
  SolicitudViewModel({required this.repository}) : super(SolicitudState.initial());

  final SolicitudRepository repository;

  void actualizarMonto(double monto) {
    state = state.copyWith(
      monto: monto,
      clearMensaje: true,
      mostrarSimulacion: false,
      clearCuotaSimulada: true,
    );
  }

  void actualizarPlazo(int plazoMeses) {
    state = state.copyWith(
      plazoMeses: plazoMeses,
      clearMensaje: true,
      mostrarSimulacion: false,
      clearCuotaSimulada: true,
    );
  }

  void actualizarDestino(String value) {
    state = state.copyWith(destinoCredito: value, clearMensaje: true);
  }

  void actualizarGarantia(String value) {
    state = state.copyWith(garantia: value, clearMensaje: true);
  }

  void actualizarTipoNegocio(String value) {
    state = state.copyWith(tipoNegocio: value, clearMensaje: true);
  }

  void actualizarNombreNegocio(String value) {
    state = state.copyWith(nombreNegocio: value, clearMensaje: true);
  }

  void actualizarDesgravamen(bool value) {
    state = state.copyWith(conDesgravamen: value, clearMensaje: true);
  }

  void simular() {
    final error = SolicitudFormValidator.validarMonto(state.monto);
    if (error != null) {
      state = state.copyWith(
        uiEstado: SolicitudUiEstado.error,
        mensaje: error,
      );
      return;
    }

    final cuota = SolicitudSimulador.calcularCuotaEstimada(
      monto: state.monto,
      plazoMeses: state.plazoMeses,
    );

    state = state.copyWith(
      uiEstado: SolicitudUiEstado.inicial,
      cuotaSimulada: cuota,
      mostrarSimulacion: true,
      clearMensaje: true,
    );
  }

  Future<SolicitudResult> enviarSolicitud() async {
    state = state.copyWith(
      uiEstado: SolicitudUiEstado.enviando,
      clearMensaje: true,
    );

    final result = await repository.crearSolicitud(state.toFormData());

    if (result.isSuccess && result.solicitud != null) {
      state = state.copyWith(
        uiEstado: SolicitudUiEstado.exito,
        ultimaSolicitud: result.solicitud,
        mensaje: result.mensaje,
      );
      return result;
    }

    state = state.copyWith(
      uiEstado: _mapErrorEstado(result.errorTipo),
      mensaje: result.mensaje,
    );
    return result;
  }

  Future<void> cargarMisSolicitudes() async {
    state = state.copyWith(
      cargandoLista: true,
      uiEstado: SolicitudUiEstado.cargando,
      clearMensaje: true,
    );

    final result = await repository.obtenerMisSolicitudes();

    if (result.isSuccess) {
      state = state.copyWith(
        uiEstado: SolicitudUiEstado.inicial,
        solicitudes: result.solicitudes ?? const [],
        cargandoLista: false,
      );
      return;
    }

    state = state.copyWith(
      uiEstado: _mapErrorEstado(result.errorTipo),
      mensaje: result.mensaje,
      cargandoLista: false,
    );
  }

  void limpiarExito() {
    state = state.copyWith(
      uiEstado: SolicitudUiEstado.inicial,
      clearUltimaSolicitud: true,
      clearMensaje: true,
    );
  }

  SolicitudUiEstado _mapErrorEstado(SolicitudErrorTipo tipo) {
    return switch (tipo) {
      SolicitudErrorTipo.noAutenticado => SolicitudUiEstado.sesionExpirada,
      SolicitudErrorTipo.validacion => SolicitudUiEstado.error,
      SolicitudErrorTipo.red => SolicitudUiEstado.error,
      SolicitudErrorTipo.servidor => SolicitudUiEstado.error,
      SolicitudErrorTipo.ninguno => SolicitudUiEstado.inicial,
    };
  }
}

final solicitudViewModelProvider =
    StateNotifierProvider<SolicitudViewModel, SolicitudState>((ref) {
  return SolicitudViewModel(
    repository: ref.watch(solicitudRepositoryProvider),
  );
});
