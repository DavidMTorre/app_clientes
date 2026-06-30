import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/network_monitor.dart';
import '../../data/providers/perfil_repository_provider.dart';
import '../../domain/models/dispositivo_cliente_model.dart';
import '../../domain/models/perfil_cliente_model.dart';
import '../../domain/models/perfil_estado_derivado.dart';
import '../../domain/models/perfil_resumen_model.dart';
import '../../domain/perfil_cache_validator.dart';
import '../../domain/perfil_constants.dart';
import '../../domain/services/perfil_mapper.dart';
import '../../domain/services/perfil_repository.dart';
import '../states/perfil_state.dart';

class PerfilViewModel extends StateNotifier<PerfilState> {
  PerfilViewModel({
    required this.repository,
    required this.networkMonitor,
  }) : super(PerfilState.initial()) {
    _connectivitySubscription =
        networkMonitor.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  final PerfilRepository repository;
  final NetworkMonitor networkMonitor;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _debounceTimer;
  Future<void>? _syncFuture;
  int _stateGeneration = 0;
  var _cargaEnCurso = false;

  bool get tienePerfil => state.resumen?.tienePerfil ?? false;

  bool get tieneDispositivos => state.resumen?.tieneDispositivos ?? false;

  int get cantidadDispositivos => state.resumen?.cantidadDispositivos ?? 0;

  bool get estaSincronizando =>
      state.estadoUi == PerfilUiEstadoDerivado.sincronizando;

  bool get estaOffline =>
      !state.online || state.estadoUi == PerfilUiEstadoDerivado.offline;

  PerfilClienteModel? get perfil => state.resumen?.perfil;

  List<DispositivoClienteModel> get dispositivos =>
      state.resumen?.dispositivos ?? const [];

  Future<void> cargar() async {
    if (_cargaEnCurso) {
      return;
    }

    _cargaEnCurso = true;
    final generation = ++_stateGeneration;

    state = state.copyWith(
      isLoading: true,
      estadoUi: PerfilUiEstadoDerivado.cargando,
      clearMensaje: true,
    );

    try {
      await _aplicarPerfilDesdeRepository(generation);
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
    state = PerfilState.initial();
  }

  /// Preparado para invocarse desde el flujo de logout (M2).
  Future<void> limpiarAlCerrarSesion(String clienteId) async {
    _debounceTimer?.cancel();
    _syncFuture = null;
    await repository.eliminarCache(clienteId);
    reiniciar();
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
      estadoUi: PerfilUiEstadoDerivado.sincronizando,
      clearMensaje: true,
    );

    final result = await repository.sincronizarPerfil();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    if (result.esExitoso) {
      state = state.copyWith(
        ultimaSincronizacion: DateTime.now(),
      );
      await _aplicarPerfilDesdeRepository(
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

  Future<void> _aplicarPerfilDesdeRepository(
    int generation, {
    String? mensaje,
  }) async {
    final isOnline = await networkMonitor.isOnline();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    PerfilResumenModel resumen;
    try {
      resumen = await repository.obtenerPerfil();
    } catch (_) {
      if (!_esGeneracionVigente(generation)) {
        return;
      }

      state = state.copyWith(
        isLoading: false,
        estadoDominio: PerfilEstadoDerivado.error,
        estadoUi: PerfilUiEstadoDerivado.error,
        mensaje: mensaje ?? 'No se pudo obtener el perfil.',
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
    final tieneDatos =
        resumenLimitado.tienePerfil || resumenLimitado.tieneDispositivos;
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
      if (tienePerfil || tieneDispositivos || state.resumen != null) {
        state = state.copyWith(
          online: false,
          estadoDominio: PerfilEstadoDerivado.offline,
          estadoUi: PerfilUiEstadoDerivado.offline,
        );
      } else {
        state = state.copyWith(online: false);
      }
      return;
    }

    state = state.copyWith(online: true);

    _debounceTimer = Timer(
      Duration(milliseconds: PerfilConstants.syncDebounceMilliseconds),
      () {
        unawaited(sincronizar());
      },
    );
  }

  PerfilResumenModel _limitarResumen(PerfilResumenModel resumen) {
    final dispositivos = resumen.dispositivos.length <=
            PerfilConstants.maxVisibleDispositivos
        ? resumen.dispositivos
        : resumen.dispositivos
            .take(PerfilConstants.maxVisibleDispositivos)
            .toList(growable: false);

    return resumen.copyWith(dispositivos: dispositivos);
  }

  PerfilEstadoDerivado _derivarEstadoDominio({
    required bool tieneDatos,
    required bool isOnline,
    required DateTime? ultimaActualizacion,
  }) {
    final cacheValida =
        PerfilCacheValidator.esCacheValida(ultimaActualizacion);

    return PerfilMapper.derivarEstado(
      PerfilDerivacionInput(
        online: isOnline,
        tieneDatos: tieneDatos,
        syncExitosa: !tieneDatos || cacheValida,
        errorSync: false,
      ),
    );
  }

  bool _esGeneracionVigente(int generation) => generation == _stateGeneration;

  PerfilUiEstadoDerivado _mapUiFromDominio(PerfilEstadoDerivado estado) {
    return switch (estado) {
      PerfilEstadoDerivado.actualizado => PerfilUiEstadoDerivado.actualizado,
      PerfilEstadoDerivado.desactualizado =>
        PerfilUiEstadoDerivado.mostrandoCache,
      PerfilEstadoDerivado.offline => PerfilUiEstadoDerivado.offline,
      PerfilEstadoDerivado.sinDatos => PerfilUiEstadoDerivado.sinDatos,
      PerfilEstadoDerivado.error => PerfilUiEstadoDerivado.error,
    };
  }
}

final perfilViewModelProvider =
    StateNotifierProvider<PerfilViewModel, PerfilState>((ref) {
  final viewModel = PerfilViewModel(
    repository: ref.watch(perfilRepositoryProvider),
    networkMonitor: ref.watch(networkMonitorProvider),
  );

  ref.onDispose(viewModel.dispose);

  return viewModel;
});
