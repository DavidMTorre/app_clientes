import '../../../../core/network/network_monitor.dart';

import '../../../auth/domain/services/cliente_auth_repository.dart';

import '../../domain/credito_cache_validator.dart';

import '../../domain/models/credito_detalle_model.dart';

import '../../domain/models/credito_estado_derivado.dart';

import '../../domain/models/credito_model.dart';

import '../../domain/models/credito_result.dart';

import '../../domain/services/credito_mapper.dart';

import '../../domain/services/credito_repository.dart';

import '../credito_sync_coordinator.dart';

import '../datasources/credito_local_datasource.dart';

import '../datasources/credito_remote_datasource.dart';

import '../models/credito_mapper_data.dart';



class CreditoRepositoryImpl implements CreditoRepository {

  CreditoRepositoryImpl({

    required this.localDatasource,

    required this.remoteDatasource,

    required this.networkMonitor,

    required this.authRepository,

    CreditoSyncCoordinator? syncCoordinator,

  }) : syncCoordinator = syncCoordinator ?? CreditoSyncCoordinator();



  final CreditoLocalDatasource localDatasource;

  final CreditoRemoteDatasource remoteDatasource;

  final NetworkMonitor networkMonitor;

  final ClienteAuthRepository authRepository;

  final CreditoSyncCoordinator syncCoordinator;



  @override

  Future<List<CreditoModel>> obtenerCreditos() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return const [];

    }



    final isOnline = await networkMonitor.isOnline();

    final hasCache = await localDatasource.existeCache(clienteId);



    if (hasCache) {

      final ultimaActualizacion =

          await localDatasource.obtenerUltimaActualizacion(clienteId);

      final cacheExpirada = ultimaActualizacion != null &&

          CreditoCacheValidator.esCacheExpirada(ultimaActualizacion);



      if (isOnline && cacheExpirada) {

        syncCoordinator.ejecutarSyncUnica(

          _syncKey(clienteId),

          () => _performSync(clienteId),

        );

      }



      return localDatasource.obtenerCreditos(clienteId);

    }



    if (!isOnline) {

      return const [];

    }



    try {

      final creditos = await syncCoordinator.ejecutarSyncUnica(

        _syncKey(clienteId),

        () => _fetchAndPersist(clienteId),

      );



      return CreditoMapperData.toCreditoModels(creditos);

    } catch (_) {

      if (await localDatasource.existeCache(clienteId)) {

        return localDatasource.obtenerCreditos(clienteId);

      }



      return const [];

    }

  }



  @override

  Future<CreditoDetalleModel?> obtenerDetalleCredito(String creditoId) async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return null;

    }



    final creditosRaw = await localDatasource.obtenerCreditosRaw(clienteId);

    if (creditosRaw != null) {

      final detalleCache = CreditoMapperData.buscarDetalleEnCache(

        creditosRaw,

        creditoId,

      );



      if (detalleCache != null) {

        return detalleCache;

      }

    }



    final isOnline = await networkMonitor.isOnline();

    if (!isOnline) {

      return null;

    }



    try {

      final response =

          await remoteDatasource.obtenerDetalleCredito(creditoId);



      if (response == null) {

        return null;

      }



      await localDatasource.actualizarCreditoEnCache(

        clienteId: clienteId,

        credito: response,

      );



      return CreditoMapperData.toCreditoDetalleModel(response);

    } catch (_) {

      final creditosRawRetry =

          await localDatasource.obtenerCreditosRaw(clienteId);

      if (creditosRawRetry != null) {

        return CreditoMapperData.buscarDetalleEnCache(

          creditosRawRetry,

          creditoId,

        );

      }



      return null;

    }

  }



  @override

  Future<CreditoResult> sincronizarCreditos() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return CreditoResult.failure(

        mensaje: 'No hay sesión activa para sincronizar créditos.',

        estado: CreditoEstadoDerivado.sinDatos,

      );

    }



    final isOnline = await networkMonitor.isOnline();

    final hasCache = await localDatasource.existeCache(clienteId);



    if (!isOnline) {

      if (hasCache) {

        return CreditoResult.success(

          mensaje: 'Datos disponibles en modo offline.',

          estado: _derivarEstado(

            tieneDatos: true,

            online: false,

            syncExitosa: false,

          ),

        );

      }



      return CreditoResult.failure(

        mensaje: 'Sin conexión y sin datos locales disponibles.',

        estado: _derivarEstado(

          tieneDatos: false,

          online: false,

          syncExitosa: false,

        ),

      );

    }



    try {

      await syncCoordinator.ejecutarSyncUnica(

        _syncKey(clienteId),

        () => _performSync(clienteId),

      );



      return CreditoResult.success(

        mensaje: 'Créditos sincronizados correctamente.',

        estado: CreditoEstadoDerivado.actualizado,

      );

    } catch (_) {

      if (hasCache) {

        return CreditoResult.failure(

          mensaje:

              'No se pudo sincronizar. Se conservan los datos almacenados localmente.',

          estado: _derivarEstado(

            tieneDatos: true,

            online: true,

            syncExitosa: false,

          ),

        );

      }



      return CreditoResult.failure(

        mensaje: 'Error al sincronizar créditos.',

        estado: _derivarEstado(

          tieneDatos: false,

          online: true,

          syncExitosa: false,

          errorSync: true,

        ),

      );

    }

  }



  @override

  Future<DateTime?> obtenerUltimaActualizacion() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return null;

    }



    return localDatasource.obtenerUltimaActualizacion(clienteId);

  }



  Future<void> _performSync(String clienteId) async {

    await localDatasource.limpiarRegistrosVencidos();

    await _fetchAndPersist(clienteId);

  }



  Future<List<Map<String, dynamic>>> _fetchAndPersist(String clienteId) async {

    final creditos = await remoteDatasource.obtenerCreditos(clienteId);



    await localDatasource.guardarCreditos(

      clienteId: clienteId,

      creditos: creditos,

    );



    return creditos;

  }



  Future<String?> _resolveClienteId() async {

    final sesion = await authRepository.obtenerSesion();

    return sesion?.clienteId;

  }



  String _syncKey(String clienteId) => 'creditos_sync_$clienteId';



  CreditoEstadoDerivado _derivarEstado({

    required bool tieneDatos,

    required bool online,

    required bool syncExitosa,

    bool errorSync = false,

  }) {

    return CreditoMapper.derivarEstado(

      CreditoDerivacionInput(

        online: online,

        tieneDatos: tieneDatos,

        syncExitosa: syncExitosa,

        errorSync: errorSync,

      ),

    );

  }

}


