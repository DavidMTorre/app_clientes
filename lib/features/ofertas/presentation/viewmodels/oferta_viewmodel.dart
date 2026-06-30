import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/network_monitor.dart';
import '../../data/providers/oferta_repository_provider.dart';
import '../../domain/models/oferta_estado_derivado.dart';
import '../../domain/models/ofertas_resumen_model.dart';
import '../../domain/oferta_cache_validator.dart';
import '../../domain/oferta_constants.dart';
import '../../domain/services/oferta_mapper.dart';
import '../../domain/services/oferta_repository.dart';
import '../states/oferta_state.dart';

class OfertaViewModel extends StateNotifier<OfertaState> {
  OfertaViewModel({
    required this.repository,
    required this.networkMonitor,
  }) : super(OfertaState.initial()) {
    _connectivitySubscription =
        networkMonitor.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  final OfertaRepository repository;
  final NetworkMonitor networkMonitor;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _debounceTimer;
  Future<void>? _syncFuture;
  int _stateGeneration = 0;
  var _cargaEnCurso = false;

  bool get tieneOfertas => state.resumen?.tieneOfertas ?? false;

  bool get tieneCreditosDisponibles =>
      state.resumen?.tieneCreditosDisponibles ?? false;

  bool get estaSincronizando =>
      state.estadoUi == OfertaUiEstadoDerivado.sincronizando;

  bool get estaOffline =>
      !state.online || state.estadoUi == OfertaUiEstadoDerivado.offline;

  int get totalOfertas => state.resumen?.totalOfertas ?? 0;

  int get totalCreditosPreaprobados =>
      state.resumen?.totalCreditosPreaprobados ?? 0;

  Future<void> cargar() async {
    if (_cargaEnCurso) {
      return;
    }

    _cargaEnCurso = true;
    final generation = ++_stateGeneration;

    state = state.copyWith(
      isLoading: true,
      estadoUi: OfertaUiEstadoDerivado.cargando,
      clearMensaje: true,
    );

    try {
      await _aplicarOfertasDesdeRepository(generation);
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
    state = OfertaState.initial();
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
      estadoUi: OfertaUiEstadoDerivado.sincronizando,
      clearMensaje: true,
    );

    final result = await repository.sincronizarOfertas();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    if (result.esExitoso) {
      state = state.copyWith(
        ultimaSincronizacion: DateTime.now(),
      );
      await _aplicarOfertasDesdeRepository(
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

  Future<void> _aplicarOfertasDesdeRepository(
    int generation, {
    String? mensaje,
  }) async {
    final isOnline = await networkMonitor.isOnline();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    OfertasResumenModel resumen;
    try {
      resumen = await repository.obtenerOfertas();
    } catch (_) {
      if (!_esGeneracionVigente(generation)) {
        return;
      }

      state = state.copyWith(
        isLoading: false,
        estadoDominio: OfertaEstadoDerivado.error,
        estadoUi: OfertaUiEstadoDerivado.error,
        mensaje: mensaje ?? 'No se pudo obtener las ofertas.',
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

    final resumenLimitado = _limitarResumen(resumen);
    final tieneDatos = resumenLimitado.ofertas.isNotEmpty ||
        resumenLimitado.creditosPreaprobados.isNotEmpty;
    final estadoDominio = _derivarEstadoDominio(
      tieneDatos: tieneDatos,
      isOnline: isOnline,
      ultimaActualizacion: ultimaActualizacion,
    );

    state = state.copyWith(
      isLoading: false,
      resumen: tieneDatos ? resumenLimitado : null,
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
      if (tieneOfertas || tieneCreditosDisponibles || state.resumen != null) {
        state = state.copyWith(
          online: false,
          estadoDominio: OfertaEstadoDerivado.offline,
          estadoUi: OfertaUiEstadoDerivado.offline,
        );
      } else {
        state = state.copyWith(online: false);
      }
      return;
    }

    state = state.copyWith(online: true);

    _debounceTimer = Timer(
      Duration(milliseconds: OfertaConstants.syncDebounceMilliseconds),
      () {
        unawaited(sincronizar());
      },
    );
  }

  OfertasResumenModel _limitarResumen(OfertasResumenModel resumen) {
    final ofertas = resumen.ofertas.length <= OfertaConstants.maxVisibleOfertas
        ? resumen.ofertas
        : resumen.ofertas
            .take(OfertaConstants.maxVisibleOfertas)
            .toList(growable: false);
    final creditosPreaprobados =
        resumen.creditosPreaprobados.length <=
                OfertaConstants.maxVisiblePreaprobados
            ? resumen.creditosPreaprobados
            : resumen.creditosPreaprobados
                .take(OfertaConstants.maxVisiblePreaprobados)
                .toList(growable: false);

    return resumen.copyWith(
      ofertas: ofertas,
      creditosPreaprobados: creditosPreaprobados,
    );
  }

  OfertaEstadoDerivado _derivarEstadoDominio({
    required bool tieneDatos,
    required bool isOnline,
    required DateTime? ultimaActualizacion,
  }) {
    final cacheValida =
        OfertaCacheValidator.esCacheValida(ultimaActualizacion);

    return OfertaMapper.derivarEstado(
      OfertaDerivacionInput(
        online: isOnline,
        tieneDatos: tieneDatos,
        syncExitosa: !tieneDatos || cacheValida,
        errorSync: false,
      ),
    );
  }

  bool _esGeneracionVigente(int generation) => generation == _stateGeneration;

  OfertaUiEstadoDerivado _mapUiFromDominio(OfertaEstadoDerivado estado) {
    return switch (estado) {
      OfertaEstadoDerivado.actualizado => OfertaUiEstadoDerivado.actualizado,
      OfertaEstadoDerivado.desactualizado =>
        OfertaUiEstadoDerivado.mostrandoCache,
      OfertaEstadoDerivado.offline => OfertaUiEstadoDerivado.offline,
      OfertaEstadoDerivado.sinDatos => OfertaUiEstadoDerivado.sinDatos,
      OfertaEstadoDerivado.error => OfertaUiEstadoDerivado.error,
    };
  }
}

final ofertaViewModelProvider =
    StateNotifierProvider<OfertaViewModel, OfertaState>((ref) {
  final viewModel = OfertaViewModel(
    repository: ref.watch(ofertaRepositoryProvider),
    networkMonitor: ref.watch(networkMonitorProvider),
  );

  ref.onDispose(viewModel.dispose);

  return viewModel;
});
