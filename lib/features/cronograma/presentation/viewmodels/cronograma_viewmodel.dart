import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/network_monitor.dart';
import '../../data/providers/cronograma_repository_provider.dart';
import '../../domain/cronograma_cache_validator.dart';
import '../../domain/cronograma_constants.dart';
import '../../domain/cronograma_hardening.dart';
import '../../domain/models/cronograma_estado_derivado.dart';
import '../../domain/models/cronograma_resumen_model.dart';
import '../../domain/models/cuota_model.dart';
import '../../domain/models/pago_model.dart';
import '../../domain/services/cronograma_mapper.dart';
import '../../domain/services/cronograma_repository.dart';
import '../states/cronograma_state.dart';

class CronogramaViewModel extends StateNotifier<CronogramaState> {
  CronogramaViewModel({
    required this.repository,
    required this.networkMonitor,
  }) : super(CronogramaState.initial()) {
    _connectivitySubscription =
        networkMonitor.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  final CronogramaRepository repository;
  final NetworkMonitor networkMonitor;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _debounceTimer;
  Future<void>? _syncFuture;
  int _stateGeneration = 0;
  var _cargaEnCurso = false;

  bool get tieneCronograma =>
      state.resumen != null && state.resumen!.cuotas.isNotEmpty;

  bool get tienePagos => state.pagos.isNotEmpty;

  bool get estaSincronizando =>
      state.estadoUi == CronogramaUiEstadoDerivado.sincronizando;

  bool get estaOffline =>
      !state.online || state.estadoUi == CronogramaUiEstadoDerivado.offline;

  int get totalCuotas => state.resumen?.totalCuotas ?? 0;

  int get cuotasPagadas => state.resumen?.cuotasPagadas ?? 0;

  int get cuotasPendientes => state.resumen?.cuotasPendientes ?? 0;

  double get porcentajeAvance => state.resumen?.porcentajeAvance ?? 0;

  int get totalPagos => state.pagos.length;

  Future<void> cargar() async {
    if (_cargaEnCurso) {
      return;
    }

    _cargaEnCurso = true;
    final generation = ++_stateGeneration;

    state = state.copyWith(
      isLoading: true,
      estadoUi: CronogramaUiEstadoDerivado.cargando,
      clearMensaje: true,
    );

    try {
      await _aplicarCronogramaDesdeRepository(generation);
    } finally {
      _cargaEnCurso = false;
    }
  }

  Future<void> sincronizar({bool forzar = false}) {
    if (_syncFuture != null && !forzar) {
      return _syncFuture!;
    }

    _debounceTimer?.cancel();
    _syncFuture = _ejecutarSincronizacion();

    return _syncFuture!.whenComplete(() {
      _syncFuture = null;
    });
  }

  Future<void> refrescar() {
    return sincronizar(forzar: true);
  }

  void reiniciar() {
    _debounceTimer?.cancel();
    _stateGeneration++;
    _cargaEnCurso = false;
    _syncFuture = null;
    state = CronogramaState.initial();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _ejecutarSincronizacion() async {
    final generation = ++_stateGeneration;

    state = state.copyWith(
      isLoading: true,
      estadoUi: CronogramaUiEstadoDerivado.sincronizando,
      clearMensaje: true,
    );

    final result = await repository.sincronizarCronograma();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    if (result.esExitoso) {
      state = state.copyWith(
        ultimaSincronizacion: DateTime.now(),
      );
      await _aplicarCronogramaDesdeRepository(
        generation,
        mensaje: result.mensaje,
      );
      return;
    }

    state = state.copyWith(
      isLoading: false,
      estadoDominio: result.estado,
      estadoUi: _mapUiFromDominio(result.estado),
      mensaje: result.mensaje,
    );
  }

  Future<void> _aplicarCronogramaDesdeRepository(
    int generation, {
    String? mensaje,
  }) async {
    final isOnline = await networkMonitor.isOnline();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    CronogramaResumenModel resumen;
    try {
      resumen = await repository.obtenerCronograma();
    } catch (_) {
      if (!_esGeneracionVigente(generation)) {
        return;
      }

      state = state.copyWith(
        isLoading: false,
        estadoDominio: CronogramaEstadoDerivado.error,
        estadoUi: CronogramaUiEstadoDerivado.error,
        mensaje: mensaje ?? 'No se pudo obtener el cronograma.',
      );
      return;
    }

    if (!_esGeneracionVigente(generation)) {
      return;
    }

    List<PagoModel> pagos;
    try {
      pagos = await repository.obtenerPagos();
    } catch (_) {
      if (!_esGeneracionVigente(generation)) {
        return;
      }

      state = state.copyWith(
        isLoading: false,
        resumen: resumen.cuotas.isEmpty ? null : resumen,
        estadoDominio: CronogramaEstadoDerivado.error,
        estadoUi: CronogramaUiEstadoDerivado.error,
        mensaje: mensaje ?? 'No se pudo obtener el historial de pagos.',
        online: isOnline,
      );
      return;
    }

    if (!_esGeneracionVigente(generation)) {
      return;
    }

    final ultimaActualizacion = await repository.obtenerUltimaActualizacion();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    final cuotasLimitadas =
        CronogramaHardening.limitarCuotasModel(resumen.cuotas);
    final pagosLimitados = CronogramaHardening.limitarPagosModel(pagos);

    final estadoDominio = _derivarEstadoDominio(
      cuotas: cuotasLimitadas,
      isOnline: isOnline,
      ultimaActualizacion: ultimaActualizacion,
    );

    state = state.copyWith(
      isLoading: false,
      resumen: cuotasLimitadas.isEmpty
          ? null
          : resumen.copyWith(cuotas: cuotasLimitadas),
      pagos: pagosLimitados,
      estadoDominio: estadoDominio,
      estadoUi: _mapUiFromDominio(estadoDominio),
      mensaje: mensaje,
      online: isOnline,
      ultimaActualizacion: ultimaActualizacion,
    );
  }

  Future<void> _onConnectivityChanged(bool isOnline) async {
    _debounceTimer?.cancel();

    if (!isOnline) {
      if (tieneCronograma || tienePagos) {
        state = state.copyWith(
          online: false,
          estadoDominio: CronogramaEstadoDerivado.offline,
          estadoUi: CronogramaUiEstadoDerivado.offline,
        );
      } else {
        state = state.copyWith(online: false);
      }
      return;
    }

    state = state.copyWith(online: true);

    _debounceTimer = Timer(
      Duration(
        milliseconds: CronogramaConstants.syncDebounceMilliseconds,
      ),
      () {
        unawaited(sincronizar());
      },
    );
  }

  CronogramaEstadoDerivado _derivarEstadoDominio({
    required List<CuotaModel> cuotas,
    required bool isOnline,
    required DateTime? ultimaActualizacion,
  }) {
    final tieneDatos = cuotas.isNotEmpty;
    final cacheValida = ultimaActualizacion != null &&
        CronogramaCacheValidator.esCacheValida(ultimaActualizacion);

    return CronogramaMapper.derivarEstado(
      CronogramaDerivacionInput(
        online: isOnline,
        tieneDatos: tieneDatos,
        syncExitosa: !tieneDatos || cacheValida,
        errorSync: false,
      ),
    );
  }

  bool _esGeneracionVigente(int generation) => generation == _stateGeneration;

  CronogramaUiEstadoDerivado _mapUiFromDominio(
    CronogramaEstadoDerivado estado,
  ) {
    return switch (estado) {
      CronogramaEstadoDerivado.actualizado =>
        CronogramaUiEstadoDerivado.actualizado,
      CronogramaEstadoDerivado.desactualizado =>
        CronogramaUiEstadoDerivado.mostrandoCache,
      CronogramaEstadoDerivado.offline => CronogramaUiEstadoDerivado.offline,
      CronogramaEstadoDerivado.sinDatos => CronogramaUiEstadoDerivado.sinDatos,
      CronogramaEstadoDerivado.error => CronogramaUiEstadoDerivado.error,
    };
  }
}

final cronogramaViewModelProvider =
    StateNotifierProvider<CronogramaViewModel, CronogramaState>((ref) {
  final viewModel = CronogramaViewModel(
    repository: ref.watch(cronogramaRepositoryProvider),
    networkMonitor: ref.watch(networkMonitorProvider),
  );

  ref.onDispose(viewModel.dispose);

  return viewModel;
});
