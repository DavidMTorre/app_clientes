import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/network_monitor.dart';
import '../../data/providers/cliente_auth_repository_provider.dart';
import '../../domain/models/auth_estado_derivado.dart';
import '../../domain/models/auth_result.dart';
import '../../domain/models/cliente_auth_model.dart';
import '../../domain/models/cliente_sesion_model.dart';
import '../../domain/services/cliente_auth_mapper.dart';
import '../../domain/services/cliente_auth_repository.dart';
import '../states/auth_state.dart';

class AuthViewModel extends StateNotifier<AuthState> {
  AuthViewModel({
    required this.repository,
    required this.networkMonitor,
  }) : super(AuthState.initial()) {
    _connectivitySubscription =
        networkMonitor.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  final ClienteAuthRepository repository;
  final NetworkMonitor networkMonitor;

  StreamSubscription<bool>? _connectivitySubscription;

  bool get estaAutenticado =>
      state.estadoDominio == AuthEstadoDerivado.autenticado;

  bool get tieneSesion => state.sesion != null;

  Future<void> inicializar() async {
    state = state.copyWith(
      isLoading: true,
      estadoUi: AuthUiEstadoDerivado.cargando,
      clearMensaje: true,
    );

    await _syncStateFromRepository();
  }

  Future<AuthResult> login({
    required String usuario,
    required String password,
    required bool recordarme,
  }) async {
    state = state.copyWith(
      isLoading: true,
      estadoUi: AuthUiEstadoDerivado.cargando,
      recordarme: recordarme,
      clearMensaje: true,
    );

    final result = await repository.login(
      usuario: usuario,
      password: password,
      recordarme: recordarme,
    );

    if (result.isSuccess && result.sesion != null) {
      final auth = result.auth ?? _authFromSesion(result.sesion!);
      final estadoDominio = ClienteAuthMapper.derivarEstado(
        auth: auth,
        sesion: result.sesion,
      );

      state = state.copyWith(
        isLoading: false,
        sesion: result.sesion,
        estadoDominio: estadoDominio,
        estadoUi: AuthUiEstadoDerivado.autenticado,
        mensaje: result.mensaje,
        recordarme: recordarme,
        ultimoLogin: auth.ultimoLogin,
        ultimaActualizacion: DateTime.now(),
      );

      return result;
    }

    final estadoUi = switch (result.estado) {
      AuthEstadoDerivado.bloqueado => AuthUiEstadoDerivado.bloqueado,
      AuthEstadoDerivado.sesionExpirada => AuthUiEstadoDerivado.sesionExpirada,
      AuthEstadoDerivado.noAutenticado => AuthUiEstadoDerivado.error,
      AuthEstadoDerivado.error => AuthUiEstadoDerivado.error,
      AuthEstadoDerivado.autenticado => AuthUiEstadoDerivado.error,
    };

    state = state.copyWith(
      isLoading: false,
      estadoDominio: result.estado,
      estadoUi: estadoUi,
      mensaje: result.mensaje,
      ultimaActualizacion: DateTime.now(),
    );

    return result;
  }

  Future<void> logout() async {
    await repository.logout();

    state = AuthState.initial().copyWith(
      estadoDominio: AuthEstadoDerivado.noAutenticado,
      estadoUi: AuthUiEstadoDerivado.noAutenticado,
      ultimaActualizacion: DateTime.now(),
    );
  }

  Future<void> refrescarSesion() async {
    await _syncStateFromRepository();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _syncStateFromRepository() async {
    if (await repository.sesionExpirada()) {
      await repository.limpiarSesionExpirada();

      state = state.copyWith(
        isLoading: false,
        clearSesion: true,
        clearUltimoLogin: true,
        estadoDominio: AuthEstadoDerivado.sesionExpirada,
        estadoUi: AuthUiEstadoDerivado.sesionExpirada,
        mensaje: 'Tu sesión ha expirado',
        ultimaActualizacion: DateTime.now(),
      );
      return;
    }

    final sesion = await repository.obtenerSesion();
    final tieneSesionActiva = await repository.tieneSesionActiva();
    final isOnline = await networkMonitor.isOnline();
    final ultimoLogin = await repository.obtenerUltimoLogin();

    if (!tieneSesionActiva || sesion == null) {
      state = state.copyWith(
        isLoading: false,
        clearSesion: true,
        clearUltimoLogin: true,
        estadoDominio: AuthEstadoDerivado.noAutenticado,
        estadoUi: AuthUiEstadoDerivado.noAutenticado,
        ultimaActualizacion: DateTime.now(),
      );
      return;
    }

    final auth = _authFromSesion(sesion);
    final estadoDominio = ClienteAuthMapper.derivarEstado(
      auth: auth,
      sesion: sesion,
    );

    if (estadoDominio == AuthEstadoDerivado.sesionExpirada) {
      await repository.limpiarSesionExpirada();

      state = state.copyWith(
        isLoading: false,
        clearSesion: true,
        clearUltimoLogin: true,
        estadoDominio: AuthEstadoDerivado.sesionExpirada,
        estadoUi: AuthUiEstadoDerivado.sesionExpirada,
        mensaje: 'Tu sesión ha expirado',
        ultimaActualizacion: DateTime.now(),
      );
      return;
    }

    final estadoUi = _resolveEstadoUi(
      estadoDominio: estadoDominio,
      isOnline: isOnline,
      sesion: sesion,
    );

    state = state.copyWith(
      isLoading: false,
      sesion: sesion,
      estadoDominio: estadoDominio,
      estadoUi: estadoUi,
      recordarme: sesion.recordarme,
      ultimoLogin: ultimoLogin,
      ultimaActualizacion: DateTime.now(),
    );
  }

  Future<void> _onConnectivityChanged(bool isOnline) async {
    if (!isOnline) {
      if (await repository.sesionExpirada()) {
        await _syncStateFromRepository();
        return;
      }

      if (state.sesion != null &&
          state.estadoDominio == AuthEstadoDerivado.autenticado) {
        state = state.copyWith(estadoUi: AuthUiEstadoDerivado.offline);
      }
      return;
    }

    await refrescarSesion();
  }

  AuthUiEstadoDerivado _resolveEstadoUi({
    required AuthEstadoDerivado estadoDominio,
    required bool isOnline,
    required ClienteSesionModel? sesion,
  }) {
    if (!isOnline &&
        sesion != null &&
        estadoDominio == AuthEstadoDerivado.autenticado) {
      return AuthUiEstadoDerivado.offline;
    }

    return _mapDominioToUi(estadoDominio);
  }

  AuthUiEstadoDerivado _mapDominioToUi(AuthEstadoDerivado estadoDominio) {
    return switch (estadoDominio) {
      AuthEstadoDerivado.autenticado => AuthUiEstadoDerivado.autenticado,
      AuthEstadoDerivado.bloqueado => AuthUiEstadoDerivado.bloqueado,
      AuthEstadoDerivado.sesionExpirada => AuthUiEstadoDerivado.sesionExpirada,
      AuthEstadoDerivado.error => AuthUiEstadoDerivado.error,
      AuthEstadoDerivado.noAutenticado => AuthUiEstadoDerivado.noAutenticado,
    };
  }

  ClienteAuthModel _authFromSesion(ClienteSesionModel sesion) {
    return ClienteAuthModel(
      id: '',
      clienteId: sesion.clienteId,
      usuario: sesion.usuario,
      estado: 'activo',
    );
  }
}

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AuthState>((ref) {
  final viewModel = AuthViewModel(
    repository: ref.watch(clienteAuthRepositoryProvider),
    networkMonitor: ref.watch(networkMonitorProvider),
  );

  ref.onDispose(viewModel.dispose);

  return viewModel;
});
