import 'dart:async';



import 'package:flutter_riverpod/legacy.dart';



import '../../../../core/network/network_monitor.dart';

import '../../data/providers/credito_repository_provider.dart';

import '../../domain/credito_cache_validator.dart';

import '../../domain/credito_constants.dart';

import '../../domain/models/credito_estado_derivado.dart';

import '../../domain/models/credito_model.dart';

import '../../domain/services/credito_mapper.dart';

import '../../domain/services/credito_repository.dart';

import '../states/credito_state.dart';



class CreditoViewModel extends StateNotifier<CreditoState> {

  CreditoViewModel({

    required this.repository,

    required this.networkMonitor,

  }) : super(CreditoState.initial()) {

    _connectivitySubscription =

        networkMonitor.onConnectivityChanged.listen(_onConnectivityChanged);

  }



  final CreditoRepository repository;

  final NetworkMonitor networkMonitor;



  StreamSubscription<bool>? _connectivitySubscription;

  Timer? _debounceTimer;

  Future<void>? _syncFuture;

  int _stateGeneration = 0;

  var _cargaEnCurso = false;



  bool get tieneCreditos => state.creditos.isNotEmpty;



  bool get tieneDetalle => state.detalleSeleccionado != null;



  bool get estaSincronizando =>

      state.estadoUi == CreditoUiEstadoDerivado.sincronizando;



  bool get estaOffline =>

      !state.online || state.estadoUi == CreditoUiEstadoDerivado.offline;



  Future<void> cargar() async {

    if (_cargaEnCurso) {

      return;

    }



    _cargaEnCurso = true;

    final generation = ++_stateGeneration;



    state = state.copyWith(

      isLoading: true,

      estadoUi: CreditoUiEstadoDerivado.cargando,

      clearMensaje: true,

    );



    try {

      await _aplicarCreditosDesdeRepository(generation);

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



  Future<void> cargarDetalle(String creditoId) async {

    final generation = ++_stateGeneration;



    state = state.copyWith(

      isLoadingDetalle: true,

      clearMensaje: true,

    );



    try {

      final detalle = await repository.obtenerDetalleCredito(creditoId);

      if (!_esGeneracionVigente(generation)) {

        return;

      }



      if (detalle == null) {

        state = state.copyWith(

          isLoadingDetalle: false,

          clearDetalle: true,

          mensaje: 'No se pudo obtener el detalle del crédito.',

        );

        return;

      }



      state = state.copyWith(

        isLoadingDetalle: false,

        detalleSeleccionado: detalle,

      );

    } catch (_) {

      if (!_esGeneracionVigente(generation)) {

        return;

      }



      state = state.copyWith(

        isLoadingDetalle: false,

        clearDetalle: true,

        mensaje: 'No se pudo obtener el detalle del crédito.',

      );

    }

  }



  void limpiarDetalle() {

    state = state.copyWith(

      clearDetalle: true,

      isLoadingDetalle: false,

      clearMensaje: true,

    );

  }



  void reiniciar() {

    _debounceTimer?.cancel();

    _stateGeneration++;

    _cargaEnCurso = false;

    _syncFuture = null;

    state = CreditoState.initial();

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

      estadoUi: CreditoUiEstadoDerivado.sincronizando,

      clearMensaje: true,

    );



    final result = await repository.sincronizarCreditos();

    if (!_esGeneracionVigente(generation)) {

      return;

    }



    if (result.esExitoso) {

      state = state.copyWith(

        ultimaSincronizacion: DateTime.now(),

      );

      await _aplicarCreditosDesdeRepository(

        generation,

        mensaje: result.mensaje,

      );

      return;

    }



    state = state.copyWith(

      isLoading: false,

      estadoDominio: result.estado,

      estadoUi: CreditoUiEstadoDerivado.error,

      mensaje: result.mensaje,

    );

  }



  Future<void> _aplicarCreditosDesdeRepository(

    int generation, {

    String? mensaje,

  }) async {

    final isOnline = await networkMonitor.isOnline();

    if (!_esGeneracionVigente(generation)) {

      return;

    }



    final creditos = await repository.obtenerCreditos();

    if (!_esGeneracionVigente(generation)) {

      return;

    }



    final ultimaActualizacion = await repository.obtenerUltimaActualizacion();

    if (!_esGeneracionVigente(generation)) {

      return;

    }



    final estadoDominio = _derivarEstadoDominio(

      creditos: creditos,

      isOnline: isOnline,

      ultimaActualizacion: ultimaActualizacion,

    );



    state = state.copyWith(

      isLoading: false,

      creditos: creditos,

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

      if (state.creditos.isNotEmpty) {

        state = state.copyWith(

          online: false,

          estadoDominio: CreditoEstadoDerivado.offline,

          estadoUi: CreditoUiEstadoDerivado.offline,

        );

      } else {

        state = state.copyWith(online: false);

      }

      return;

    }



    state = state.copyWith(online: true);



    _debounceTimer = Timer(

      const Duration(

        milliseconds: CreditoConstants.syncDebounceMilliseconds,

      ),

      () {

        unawaited(sincronizar());

      },

    );

  }



  CreditoEstadoDerivado _derivarEstadoDominio({

    required List<CreditoModel> creditos,

    required bool isOnline,

    required DateTime? ultimaActualizacion,

  }) {

    final tieneDatos = creditos.isNotEmpty;

    final cacheValida = ultimaActualizacion != null &&

        CreditoCacheValidator.esCacheValida(ultimaActualizacion);



    return CreditoMapper.derivarEstado(

      CreditoDerivacionInput(

        online: isOnline,

        tieneDatos: tieneDatos,

        syncExitosa: !tieneDatos || cacheValida,

        errorSync: false,

      ),

    );

  }



  bool _esGeneracionVigente(int generation) => generation == _stateGeneration;



  CreditoUiEstadoDerivado _mapUiFromDominio(CreditoEstadoDerivado estado) {

    return switch (estado) {

      CreditoEstadoDerivado.actualizado => CreditoUiEstadoDerivado.actualizado,

      CreditoEstadoDerivado.desactualizado =>

        CreditoUiEstadoDerivado.mostrandoCache,

      CreditoEstadoDerivado.offline => CreditoUiEstadoDerivado.offline,

      CreditoEstadoDerivado.sinDatos => CreditoUiEstadoDerivado.sinDatos,

      CreditoEstadoDerivado.error => CreditoUiEstadoDerivado.error,

    };

  }

}



final creditoViewModelProvider =

    StateNotifierProvider<CreditoViewModel, CreditoState>((ref) {

  final viewModel = CreditoViewModel(

    repository: ref.watch(creditoRepositoryProvider),

    networkMonitor: ref.watch(networkMonitorProvider),

  );



  ref.onDispose(viewModel.dispose);



  return viewModel;

});


