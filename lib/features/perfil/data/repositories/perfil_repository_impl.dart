import '../../../../core/network/network_monitor.dart';

import '../../../auth/domain/services/cliente_auth_repository.dart';

import '../../domain/models/dispositivo_cliente_model.dart';

import '../../domain/models/perfil_cliente_model.dart';

import '../../domain/models/perfil_estado_derivado.dart';

import '../../domain/models/perfil_resumen_model.dart';

import '../../domain/models/perfil_result.dart';

import '../../domain/perfil_cache_validator.dart';

import '../../domain/services/perfil_mapper.dart';

import '../../domain/services/perfil_repository.dart';

import '../datasources/perfil_local_datasource.dart';

import '../datasources/perfil_remote_datasource.dart';

import '../perfil_sync_coordinator.dart';



class PerfilRepositoryImpl implements PerfilRepository {

  PerfilRepositoryImpl({

    required this.localDatasource,

    required this.remoteDatasource,

    required this.networkMonitor,

    required this.authRepository,

    PerfilSyncCoordinator? syncCoordinator,

  }) : syncCoordinator = syncCoordinator ?? PerfilSyncCoordinator();



  final PerfilLocalDatasource localDatasource;

  final PerfilRemoteDatasource remoteDatasource;

  final NetworkMonitor networkMonitor;

  final ClienteAuthRepository authRepository;

  final PerfilSyncCoordinator syncCoordinator;



  static const _resumenVacio = PerfilResumenModel(

    perfil: null,

    dispositivos: [],

    estado: PerfilEstadoDerivado.sinDatos,

  );



  @override

  Future<PerfilResumenModel> obtenerPerfil() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return _resumenVacio;

    }



    await localDatasource.limpiarRegistrosVencidos();



    final isOnline = await networkMonitor.isOnline();

    final hasCache = await localDatasource.existeCache(clienteId);



    if (hasCache) {

      final ultimaActualizacion =

          await localDatasource.obtenerUltimaActualizacion(clienteId);

      final cacheExpirada =

          PerfilCacheValidator.esCacheExpirada(ultimaActualizacion);



      if (isOnline && cacheExpirada) {

        syncCoordinator.ejecutarSyncUnica(

          _syncKey(clienteId),

          () => _performSync(clienteId),

        );

      }



      final perfil = await localDatasource.obtenerPerfil(clienteId);

      final dispositivos = await localDatasource.obtenerDispositivos(clienteId);



      return _buildResumen(

        perfil: perfil,

        dispositivos: dispositivos,

        isOnline: isOnline,

        ultimaActualizacion: ultimaActualizacion,

      );

    }



    if (!isOnline) {

      return _resumenVacio;

    }



    try {

      await syncCoordinator.ejecutarSyncUnica(

        _syncKey(clienteId),

        () => _performSync(clienteId),

      );



      final perfil = await localDatasource.obtenerPerfil(clienteId);

      final dispositivos = await localDatasource.obtenerDispositivos(clienteId);

      final ultimaActualizacion =

          await localDatasource.obtenerUltimaActualizacion(clienteId);



      return _buildResumen(

        perfil: perfil,

        dispositivos: dispositivos,

        isOnline: isOnline,

        ultimaActualizacion: ultimaActualizacion,

        syncExitosa: true,

      );

    } catch (_) {

      if (await localDatasource.existeCache(clienteId)) {

        final perfil = await localDatasource.obtenerPerfil(clienteId);

        final dispositivos =

            await localDatasource.obtenerDispositivos(clienteId);

        final ultimaActualizacion =

            await localDatasource.obtenerUltimaActualizacion(clienteId);



        return _buildResumen(

          perfil: perfil,

          dispositivos: dispositivos,

          isOnline: isOnline,

          ultimaActualizacion: ultimaActualizacion,

          syncExitosa: false,

        );

      }



      return _resumenVacio;

    }

  }



  @override

  Future<PerfilResult> sincronizarPerfil() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return PerfilResult.failure(

        mensaje: 'No hay sesión activa para sincronizar el perfil.',

        estado: PerfilEstadoDerivado.sinDatos,

      );

    }



    await localDatasource.limpiarRegistrosVencidos();



    final isOnline = await networkMonitor.isOnline();

    final hasCache = await localDatasource.existeCache(clienteId);



    if (!isOnline) {

      if (hasCache) {

        return PerfilResult.success(

          mensaje: 'Datos disponibles en modo offline.',

          estado: _derivarEstado(

            tieneDatos: true,

            online: false,

            syncExitosa: false,

          ),

        );

      }



      return PerfilResult.failure(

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



      return PerfilResult.success(

        mensaje: 'Perfil sincronizado correctamente.',

        estado: PerfilEstadoDerivado.actualizado,

      );

    } catch (_) {

      if (hasCache) {

        return PerfilResult.failure(

          mensaje:

              'No se pudo sincronizar. Se conservan los datos almacenados localmente.',

          estado: _derivarEstado(

            tieneDatos: true,

            online: true,

            syncExitosa: false,

          ),

        );

      }



      return PerfilResult.failure(

        mensaje: 'Error al sincronizar el perfil.',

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



    await localDatasource.limpiarRegistrosVencidos();



    return localDatasource.obtenerUltimaActualizacion(clienteId);

  }



  @override

  Future<void> eliminarCache(String clienteId) async {

    await localDatasource.eliminarCache(clienteId);

  }



  Future<void> _performSync(String clienteId) async {

    await localDatasource.limpiarRegistrosVencidos();



    final perfilRaw = await remoteDatasource.obtenerPerfil(clienteId);

    final dispositivosRaw =

        await remoteDatasource.obtenerDispositivos(clienteId);



    await localDatasource.guardarPerfil(

      clienteId: clienteId,

      perfil: perfilRaw,

    );



    await localDatasource.guardarDispositivos(

      clienteId: clienteId,

      dispositivos: dispositivosRaw,

    );

  }



  PerfilResumenModel _buildResumen({

    required PerfilClienteModel? perfil,

    required List<DispositivoClienteModel> dispositivos,

    required bool isOnline,

    required DateTime? ultimaActualizacion,

    bool syncExitosa = true,

  }) {

    final tieneDatos = perfil != null || dispositivos.isNotEmpty;

    final cacheValida =

        PerfilCacheValidator.esCacheValida(ultimaActualizacion);



    final estado = PerfilMapper.derivarEstado(

      PerfilDerivacionInput(

        online: isOnline,

        tieneDatos: tieneDatos,

        syncExitosa: !tieneDatos || (syncExitosa && cacheValida),

        errorSync: false,

      ),

    );



    return PerfilResumenModel(

      perfil: perfil,

      dispositivos: dispositivos,

      estado: estado,

    );

  }



  Future<String?> _resolveClienteId() async {

    final sesion = await authRepository.obtenerSesion();

    return sesion?.clienteId;

  }



  String _syncKey(String clienteId) => 'perfil_sync_$clienteId';



  PerfilEstadoDerivado _derivarEstado({

    required bool tieneDatos,

    required bool online,

    required bool syncExitosa,

    bool errorSync = false,

  }) {

    return PerfilMapper.derivarEstado(

      PerfilDerivacionInput(

        online: online,

        tieneDatos: tieneDatos,

        syncExitosa: syncExitosa,

        errorSync: errorSync,

      ),

    );

  }

}


