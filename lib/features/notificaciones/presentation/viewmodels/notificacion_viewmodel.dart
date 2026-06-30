import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/domain/services/cliente_auth_repository.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../data/providers/notificacion_repository_provider.dart';
import '../../domain/models/dispositivo_cliente_model.dart';
import '../../domain/models/notificacion_estado_derivado.dart';
import '../../domain/models/notificacion_model.dart';
import '../../domain/notificacion_cache_validator.dart';
import '../../domain/notificacion_constants.dart';
import '../../domain/services/notificacion_mapper.dart';
import '../../domain/services/notificacion_repository.dart';
import '../states/notificacion_state.dart';

class NotificacionViewModel extends StateNotifier<NotificacionState> {
  NotificacionViewModel({
    required this.repository,
    required this.networkMonitor,
    required this.notificationService,
    required this.authRepository,
  }) : super(NotificacionState.initial()) {
    _connectivitySubscription =
        networkMonitor.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  final NotificacionRepository repository;
  final NetworkMonitor networkMonitor;
  final NotificationService notificationService;
  final ClienteAuthRepository authRepository;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _debounceTimer;
  Future<void>? _syncFuture;
  int _stateGeneration = 0;
  var _cargaEnCurso = false;
  var _registroDispositivoEnCurso = false;
  var _registroDispositivoCompletado = false;

  bool get tieneNotificaciones => state.notificaciones.isNotEmpty;

  bool get hayNoLeidas => cantidadNoLeidas > 0;

  int get cantidadNoLeidas =>
      state.notificaciones.where((n) => !n.estaLeida).length;

  int get cantidadLeidas =>
      state.notificaciones.where((n) => n.estaLeida).length;

  int get cantidadTotal => state.notificaciones.length;

  bool get estaSincronizando =>
      state.estadoUi == NotificacionUiEstadoDerivado.sincronizando;

  bool get estaOffline =>
      !state.online || state.estadoUi == NotificacionUiEstadoDerivado.offline;

  Future<void> cargar() async {
    if (_cargaEnCurso) {
      return;
    }

    _cargaEnCurso = true;
    final generation = ++_stateGeneration;

    state = state.copyWith(
      isLoading: true,
      estadoUi: NotificacionUiEstadoDerivado.cargando,
      clearMensaje: true,
    );

    try {
      await _aplicarNotificacionesDesdeRepository(generation);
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

  Future<void> marcarComoLeida(String id) async {
    final notificacionesOptimistas = state.notificaciones
        .map(
          (notificacion) => notificacion.id == id
              ? notificacion.copyWith(leida: true)
              : notificacion,
        )
        .toList(growable: false);

    state = state.copyWith(
      notificaciones: notificacionesOptimistas,
      clearMensaje: true,
    );

    try {
      await repository.marcarComoLeida(id);
    } catch (_) {
      state = state.copyWith(
        mensaje:
            'No se pudo sincronizar la lectura. Se conserva el cambio local.',
      );
    }
  }

  Future<void> marcarTodasComoLeidas() async {
    final notificacionesOptimistas = state.notificaciones
        .map((notificacion) => notificacion.copyWith(leida: true))
        .toList(growable: false);

    state = state.copyWith(
      notificaciones: notificacionesOptimistas,
      clearMensaje: true,
    );

    try {
      await repository.marcarTodasComoLeidas();
    } catch (_) {
      state = state.copyWith(
        mensaje:
            'No se pudo sincronizar la lectura. Se conserva el cambio local.',
      );
    }
  }

  Future<void> registrarDispositivo() async {
    if (_registroDispositivoEnCurso || _registroDispositivoCompletado) {
      return;
    }

    _registroDispositivoEnCurso = true;

    try {
      final sesion = await authRepository.obtenerSesion();
      if (sesion == null) {
        return;
      }

      final token = await notificationService.obtenerTokenFcm();
      if (token == null || token.isEmpty) {
        return;
      }

      final dispositivo = DispositivoClienteModel(
        id: sesion.clienteId,
        clienteId: sesion.clienteId,
        tokenFcm: token,
        plataforma: _resolvePlataforma(),
        activo: true,
        createdAt: DateTime.now(),
      );

      await repository.registrarDispositivo(dispositivo);
    } catch (_) {
      // Registro silencioso: no interrumpe la UI.
    } finally {
      _registroDispositivoEnCurso = false;
      _registroDispositivoCompletado = true;
    }
  }

  void reiniciar() {
    _debounceTimer?.cancel();
    _stateGeneration++;
    _cargaEnCurso = false;
    _syncFuture = null;
    _registroDispositivoEnCurso = false;
    _registroDispositivoCompletado = false;
    state = NotificacionState.initial();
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
      estadoUi: NotificacionUiEstadoDerivado.sincronizando,
      clearMensaje: true,
    );

    final result = await repository.sincronizarNotificaciones();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    if (result.esExitoso) {
      state = state.copyWith(
        ultimaSincronizacion: DateTime.now(),
      );
      await _aplicarNotificacionesDesdeRepository(
        generation,
        mensaje: result.mensaje,
      );
      return;
    }

    state = state.copyWith(
      isLoading: false,
      estadoDominio: result.estado,
      estadoUi: NotificacionUiEstadoDerivado.error,
      mensaje: result.mensaje,
    );
  }

  Future<void> _aplicarNotificacionesDesdeRepository(
    int generation, {
    String? mensaje,
  }) async {
    final isOnline = await networkMonitor.isOnline();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    final notificaciones = await repository.obtenerNotificaciones();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    final ultimaActualizacion = await repository.obtenerUltimaActualizacion();
    if (!_esGeneracionVigente(generation)) {
      return;
    }

    final estadoDominio = _derivarEstadoDominio(
      notificaciones: notificaciones,
      isOnline: isOnline,
      ultimaActualizacion: ultimaActualizacion,
    );

    state = state.copyWith(
      isLoading: false,
      notificaciones: notificaciones,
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
      if (state.notificaciones.isNotEmpty) {
        state = state.copyWith(
          online: false,
          estadoDominio: NotificacionEstadoDerivado.offline,
          estadoUi: NotificacionUiEstadoDerivado.offline,
        );
      } else {
        state = state.copyWith(online: false);
      }
      return;
    }

    state = state.copyWith(online: true);

    _debounceTimer = Timer(
      Duration(
        milliseconds: NotificacionConstants.syncDebounceMilliseconds,
      ),
      () {
        unawaited(sincronizar());
      },
    );
  }

  NotificacionEstadoDerivado _derivarEstadoDominio({
    required List<NotificacionModel> notificaciones,
    required bool isOnline,
    required DateTime? ultimaActualizacion,
  }) {
    final tieneDatos = notificaciones.isNotEmpty;
    final cacheValida = ultimaActualizacion != null &&
        NotificacionCacheValidator.esCacheValida(ultimaActualizacion);

    return NotificacionMapper.derivarEstado(
      NotificacionDerivacionInput(
        online: isOnline,
        tieneDatos: tieneDatos,
        syncExitosa: !tieneDatos || cacheValida,
        errorSync: false,
      ),
    );
  }

  bool _esGeneracionVigente(int generation) => generation == _stateGeneration;

  NotificacionUiEstadoDerivado _mapUiFromDominio(
    NotificacionEstadoDerivado estado,
  ) {
    return switch (estado) {
      NotificacionEstadoDerivado.actualizado =>
        NotificacionUiEstadoDerivado.actualizado,
      NotificacionEstadoDerivado.desactualizado =>
        NotificacionUiEstadoDerivado.mostrandoCache,
      NotificacionEstadoDerivado.offline =>
        NotificacionUiEstadoDerivado.offline,
      NotificacionEstadoDerivado.sinDatos =>
        NotificacionUiEstadoDerivado.sinDatos,
      NotificacionEstadoDerivado.error => NotificacionUiEstadoDerivado.error,
    };
  }

  String _resolvePlataforma() {
    if (kIsWeb) {
      return 'web';
    }

    if (Platform.isAndroid) {
      return 'android';
    }

    if (Platform.isIOS) {
      return 'ios';
    }

    return 'unknown';
  }
}

extension NotificacionServiceToken on NotificationService {
  Future<String?> obtenerTokenFcm() async {
    await requestPermissions();
    return null;
  }
}

final notificacionViewModelProvider =
    StateNotifierProvider<NotificacionViewModel, NotificacionState>((ref) {
  final viewModel = NotificacionViewModel(
    repository: ref.watch(notificacionRepositoryProvider),
    networkMonitor: ref.watch(networkMonitorProvider),
    notificationService: ref.watch(notificationServiceProvider),
    authRepository: ref.watch(clienteAuthRepositoryProvider),
  );

  ref.onDispose(viewModel.dispose);

  return viewModel;
});
