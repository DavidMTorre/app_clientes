import '../../../../core/network/network_monitor.dart';

import '../../../auth/domain/services/cliente_auth_repository.dart';

import '../../domain/models/dispositivo_cliente_model.dart';

import '../../domain/models/notificacion_estado_derivado.dart';

import '../../domain/models/notificacion_model.dart';

import '../../domain/models/notificacion_result.dart';

import '../../domain/notificacion_cache_validator.dart';

import '../../domain/notificacion_constants.dart';

import '../../domain/services/notificacion_mapper.dart';

import '../../domain/services/notificacion_repository.dart';

import '../datasources/notificacion_local_datasource.dart';

import '../datasources/notificacion_remote_datasource.dart';

import '../models/notificacion_mapper_data.dart';

import '../notificacion_sync_coordinator.dart';



class NotificacionRepositoryImpl implements NotificacionRepository {

  NotificacionRepositoryImpl({

    required this.localDatasource,

    required this.remoteDatasource,

    required this.networkMonitor,

    required this.authRepository,

    NotificacionSyncCoordinator? syncCoordinator,

  }) : syncCoordinator = syncCoordinator ?? NotificacionSyncCoordinator();



  final NotificacionLocalDatasource localDatasource;

  final NotificacionRemoteDatasource remoteDatasource;

  final NetworkMonitor networkMonitor;

  final ClienteAuthRepository authRepository;

  final NotificacionSyncCoordinator syncCoordinator;



  @override

  Future<List<NotificacionModel>> obtenerNotificaciones() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return const [];

    }



    await localDatasource.limpiarRegistrosVencidos();



    final isOnline = await networkMonitor.isOnline();

    final hasLocal = await localDatasource.existenNotificaciones(clienteId);



    if (hasLocal) {

      final ultimaActualizacion =

          await localDatasource.obtenerUltimaActualizacion(clienteId);

      final cacheExpirada = ultimaActualizacion != null &&

          NotificacionCacheValidator.esCacheExpirada(ultimaActualizacion);



      if (isOnline && cacheExpirada) {

        syncCoordinator.ejecutarSyncUnica(

          _syncKey(clienteId),

          () => _performSync(clienteId),

        );

      }



      return localDatasource.obtenerNotificaciones(clienteId);

    }



    if (!isOnline) {

      return const [];

    }



    try {

      await syncCoordinator.ejecutarSyncUnica(

        _syncKey(clienteId),

        () => _performSync(clienteId),

      );



      return localDatasource.obtenerNotificaciones(clienteId);

    } catch (_) {

      if (await localDatasource.existenNotificaciones(clienteId)) {

        return localDatasource.obtenerNotificaciones(clienteId);

      }



      return const [];

    }

  }



  @override

  Future<NotificacionResult> sincronizarNotificaciones() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return NotificacionResult.failure(

        mensaje: 'No hay sesión activa para sincronizar notificaciones.',

        estado: NotificacionEstadoDerivado.sinDatos,

      );

    }



    final isOnline = await networkMonitor.isOnline();

    final hasLocal = await localDatasource.existenNotificaciones(clienteId);



    if (!isOnline) {

      if (hasLocal) {

        return NotificacionResult.success(

          mensaje: 'Datos disponibles en modo offline.',

          estado: _derivarEstado(

            tieneDatos: true,

            online: false,

            syncExitosa: false,

          ),

        );

      }



      return NotificacionResult.failure(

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



      return NotificacionResult.success(

        mensaje: 'Notificaciones sincronizadas correctamente.',

        estado: NotificacionEstadoDerivado.actualizado,

      );

    } catch (_) {

      if (hasLocal) {

        return NotificacionResult.failure(

          mensaje:

              'No se pudo sincronizar. Se conservan los datos almacenados localmente.',

          estado: _derivarEstado(

            tieneDatos: true,

            online: true,

            syncExitosa: false,

          ),

        );

      }



      return NotificacionResult.failure(

        mensaje: 'Error al sincronizar notificaciones.',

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

  Future<void> marcarComoLeida(String notificacionId) async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return;

    }



    final isOnline = await networkMonitor.isOnline();



    await localDatasource.marcarComoLeidaLocal(

      clienteId: clienteId,

      notificacionId: notificacionId,

    );



    if (isOnline) {

      try {

        await remoteDatasource.marcarComoLeida(notificacionId);

        return;

      } catch (_) {

        // Encolar si falla remoto preservando estado local.

      }

    }



    await localDatasource.encolarMarcarComoLeida(

      notificacionId: notificacionId,

      clienteId: clienteId,

    );

  }



  @override

  Future<void> marcarTodasComoLeidas() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return;

    }



    final isOnline = await networkMonitor.isOnline();



    await localDatasource.marcarTodasComoLeidasLocal(clienteId);



    if (isOnline) {

      try {

        await remoteDatasource.marcarTodasComoLeidas(clienteId);

        return;

      } catch (_) {

        // Encolar si falla remoto preservando estado local.

      }

    }



    await localDatasource.encolarMarcarTodasComoLeidas(clienteId: clienteId);

  }



  @override

  Future<DateTime?> obtenerUltimaActualizacion() async {

    final clienteId = await _resolveClienteId();

    if (clienteId == null) {

      return null;

    }



    return localDatasource.obtenerUltimaActualizacion(clienteId);

  }



  @override

  Future<void> registrarDispositivo(DispositivoClienteModel dispositivo) async {

    final plataforma = dispositivo.plataforma ?? 'android';



    await localDatasource.guardarDispositivo(

      clienteId: dispositivo.clienteId,

      tokenFcm: dispositivo.tokenFcm,

      plataforma: plataforma,

      activo: dispositivo.activo,

    );



    final isOnline = await networkMonitor.isOnline();

    if (!isOnline) {

      return;

    }



    try {

      final remotoExistente =

          await remoteDatasource.obtenerDispositivo(dispositivo.clienteId);



      if (remotoExistente != null &&

          remotoExistente['token_fcm'] != dispositivo.tokenFcm) {

        await remoteDatasource.actualizarToken(

          dispositivoId: remotoExistente['id'] as String,

          tokenFcm: dispositivo.tokenFcm,

          plataforma: plataforma,

        );

        return;

      }



      await remoteDatasource.registrarDispositivo(

        clienteId: dispositivo.clienteId,

        tokenFcm: dispositivo.tokenFcm,

        plataforma: plataforma,

      );

    } catch (_) {

      // Dispositivo queda registrado localmente para reintento posterior.

    }

  }



  Future<void> _performSync(String clienteId) async {

    await localDatasource.limpiarRegistrosVencidos();

    await _procesarOperacionesPendientes(clienteId);

    await _fetchAndPersist(clienteId);

  }



  Future<void> _fetchAndPersist(String clienteId) async {

    final notificaciones =

        await remoteDatasource.obtenerNotificaciones(clienteId);



    final limited = notificaciones.length >

            NotificacionConstants.maxNotificacionesPorSync

        ? notificaciones

            .take(NotificacionConstants.maxNotificacionesPorSync)

            .toList(growable: false)

        : notificaciones;



    await localDatasource.guardarNotificaciones(

      clienteId: clienteId,

      notificaciones: limited,

    );

  }



  Future<void> _procesarOperacionesPendientes(String clienteId) async {

    final operaciones = await localDatasource.obtenerOperacionesPendientes();



    for (final operacion in operaciones) {

      final opId = operacion['id'] as String;

      final tipo = operacion['tipo_operacion'] as String;

      final payload = NotificacionMapperData.decodePayload(

        operacion['payload_json'] as String,

      );



      final opClienteId = payload['cliente_id'] as String?;

      if (opClienteId != null && opClienteId != clienteId) {

        continue;

      }



      try {

        if (tipo == NotificacionMapperData.tipoMarcarLeida) {

          await remoteDatasource.marcarComoLeida(

            payload['notificacion_id'] as String,

          );

        } else if (tipo == NotificacionMapperData.tipoMarcarTodas) {

          await remoteDatasource.marcarTodasComoLeidas(clienteId);

        }



        await localDatasource.eliminarOperacionPendiente(opId);

      } catch (_) {

        // Mantener operación pendiente para reintento.

      }

    }

  }



  Future<String?> _resolveClienteId() async {

    final sesion = await authRepository.obtenerSesion();

    return sesion?.clienteId;

  }



  String _syncKey(String clienteId) => 'notificaciones_sync_$clienteId';



  NotificacionEstadoDerivado _derivarEstado({

    required bool tieneDatos,

    required bool online,

    required bool syncExitosa,

    bool errorSync = false,

  }) {

    return NotificacionMapper.derivarEstado(

      NotificacionDerivacionInput(

        online: online,

        tieneDatos: tieneDatos,

        syncExitosa: syncExitosa,

        errorSync: errorSync,

      ),

    );

  }

}

