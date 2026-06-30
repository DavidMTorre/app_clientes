import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/network_monitor.dart';
import '../../data/providers/dashboard_repository_provider.dart';
import '../../domain/dashboard_constants.dart';
import '../../domain/models/dashboard_estado_derivado.dart';
import '../../domain/services/dashboard_repository.dart';
import '../states/dashboard_state.dart';

class DashboardViewModel extends StateNotifier<DashboardState> {
  DashboardViewModel({
    required this.repository,
    required this.networkMonitor,
  }) : super(DashboardState.initial()) {
    _connectivitySubscription =
        networkMonitor.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  final DashboardRepository repository;
  final NetworkMonitor networkMonitor;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _debounceTimer;
  Future<void>? _syncFuture;
  int _stateGeneration = 0;
  var _cargaEnCurso = false;

  Future<void> cargar() async {
    if (_cargaEnCurso) {
      return;
    }

    _cargaEnCurso = true;
    final generation = ++_stateGeneration;

    state = state.copyWith(
      isLoading: true,
      estadoUi: DashboardUiEstadoDerivado.cargando,
      clearMensaje: true,
    );

    try {
      await _aplicarDashboardDesdeRepository(generation);
    } finally {
      _cargaEnCurso = false;
    }
  }

  Future<void> sincronizar({bool forzar = false}) {
    if (_syncFuture != null && !forzar) {
      return _syncFuture!;
    }

    _debounceTimer?.cancel();
    _syncFuture = _ejecutarSincronizacion(forzar: forzar);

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
    state = DashboardState.initial();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _ejecutarSincronizacion({required bool forzar}) async {
    final generation = ++_stateGeneration;

    state = state.copyWith(
      isLoading: true,
      estadoUi: DashboardUiEstadoDerivado.sincronizando,
      clearMensaje: true,
    );

    final result = await repository.sincronizarDashboard();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    if (result.esExitoso) {
      await _aplicarDashboardDesdeRepository(
        generation,
        mensaje: result.mensaje,
      );
      return;
    }

    state = state.copyWith(
      isLoading: false,
      estadoDominio: result.estado,
      estadoUi: DashboardUiEstadoDerivado.error,
      mensaje: result.mensaje,
    );
  }

  Future<void> _aplicarDashboardDesdeRepository(
    int generation, {
    String? mensaje,
  }) async {
    final isOnline = await networkMonitor.isOnline();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    final dashboard = await repository.obtenerDashboard();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    final ultimaActualizacion = await repository.obtenerUltimaActualizacion();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    if (dashboard == null) {
      state = state.copyWith(
        isLoading: false,
        clearDashboard: true,
        estadoDominio: DashboardEstadoDerivado.sinDatos,
        estadoUi: DashboardUiEstadoDerivado.sinDatos,
        mensaje: mensaje,
        online: isOnline,
        ultimaActualizacion: ultimaActualizacion,
      );
      return;
    }

    state = state.copyWith(
      isLoading: false,
      dashboard: dashboard,
      estadoDominio: dashboard.estado,
      estadoUi: _mapUiFromDominio(dashboard.estado),
      mensaje: mensaje,
      online: isOnline,
      ultimaActualizacion: dashboard.ultimaActualizacion ?? ultimaActualizacion,
    );
  }

  Future<void> _onConnectivityChanged(bool isOnline) async {
    _debounceTimer?.cancel();

    if (!isOnline) {
      if (state.dashboard != null) {
        state = state.copyWith(
          online: false,
          estadoUi: DashboardUiEstadoDerivado.offline,
        );
      } else {
        state = state.copyWith(online: false);
      }
      return;
    }

    state = state.copyWith(online: true);

    _debounceTimer = Timer(
      const Duration(
        milliseconds: DashboardConstants.syncDebounceMilliseconds,
      ),
      () {
        unawaited(sincronizar());
      },
    );
  }

  bool _esGeneracionVigente(int generation) => generation == _stateGeneration;

  DashboardUiEstadoDerivado _mapUiFromDominio(DashboardEstadoDerivado estado) {
    return switch (estado) {
      DashboardEstadoDerivado.offline => DashboardUiEstadoDerivado.offline,
      DashboardEstadoDerivado.desactualizado =>
        DashboardUiEstadoDerivado.mostrandoCache,
      DashboardEstadoDerivado.sinDatos => DashboardUiEstadoDerivado.sinDatos,
      DashboardEstadoDerivado.error => DashboardUiEstadoDerivado.error,
      DashboardEstadoDerivado.actualizado => DashboardUiEstadoDerivado.actualizado,
      DashboardEstadoDerivado.cargando => DashboardUiEstadoDerivado.cargando,
    };
  }
}

final dashboardViewModelProvider =
    StateNotifierProvider<DashboardViewModel, DashboardState>((ref) {
  final viewModel = DashboardViewModel(
    repository: ref.watch(dashboardRepositoryProvider),
    networkMonitor: ref.watch(networkMonitorProvider),
  );

  ref.onDispose(viewModel.dispose);

  return viewModel;
});
