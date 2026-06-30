import '../../../../core/network/network_monitor.dart';
import '../../../auth/domain/services/cliente_auth_repository.dart';
import '../../domain/cronograma_cache_validator.dart';
import '../../domain/cronograma_hardening.dart';
import '../../domain/models/cronograma_estado_derivado.dart';
import '../../domain/models/cronograma_resumen_model.dart';
import '../../domain/models/cronograma_result.dart';
import '../../domain/models/cuota_model.dart';
import '../../domain/models/pago_model.dart';
import '../../domain/services/cronograma_mapper.dart';
import '../../domain/services/cronograma_repository.dart';
import '../cronograma_sync_coordinator.dart';
import '../datasources/cronograma_local_datasource.dart';
import '../datasources/cronograma_remote_datasource.dart';

class CronogramaRepositoryImpl implements CronogramaRepository {
  CronogramaRepositoryImpl({
    required this.localDatasource,
    required this.remoteDatasource,
    required this.networkMonitor,
    required this.authRepository,
    CronogramaSyncCoordinator? syncCoordinator,
  }) : syncCoordinator = syncCoordinator ?? CronogramaSyncCoordinator();

  final CronogramaLocalDatasource localDatasource;
  final CronogramaRemoteDatasource remoteDatasource;
  final NetworkMonitor networkMonitor;
  final ClienteAuthRepository authRepository;
  final CronogramaSyncCoordinator syncCoordinator;

  @override
  Future<CronogramaResumenModel> obtenerCronograma() async {
    final clienteId = await _resolveClienteId();
    if (clienteId == null) {
      return const CronogramaResumenModel(
        cuotas: [],
        estado: CronogramaEstadoDerivado.sinDatos,
      );
    }

    await localDatasource.limpiarRegistrosVencidos();

    final isOnline = await networkMonitor.isOnline();
    final hasCache = await localDatasource.existeCache(clienteId);

    if (hasCache) {
      final ultimaActualizacion =
          await localDatasource.obtenerUltimaActualizacion(clienteId);
      final cacheExpirada = ultimaActualizacion != null &&
          CronogramaCacheValidator.esCacheExpirada(ultimaActualizacion);

      if (isOnline && cacheExpirada) {
        syncCoordinator.ejecutarSyncUnica(
          _syncKey(clienteId),
          () => _performSync(clienteId),
        );
      }

      final cuotas = await localDatasource.obtenerCronograma(clienteId);
      return _buildResumen(
        cuotas: cuotas,
        isOnline: isOnline,
        ultimaActualizacion: ultimaActualizacion,
      );
    }

    if (!isOnline) {
      return const CronogramaResumenModel(
        cuotas: [],
        estado: CronogramaEstadoDerivado.sinDatos,
      );
    }

    try {
      await syncCoordinator.ejecutarSyncUnica(
        _syncKey(clienteId),
        () => _performSync(clienteId),
      );

      final cuotas = await localDatasource.obtenerCronograma(clienteId);
      final ultimaActualizacion =
          await localDatasource.obtenerUltimaActualizacion(clienteId);

      return _buildResumen(
        cuotas: cuotas,
        isOnline: isOnline,
        ultimaActualizacion: ultimaActualizacion,
        syncExitosa: true,
      );
    } catch (_) {
      if (await localDatasource.existeCache(clienteId)) {
        final cuotas = await localDatasource.obtenerCronograma(clienteId);
        final ultimaActualizacion =
            await localDatasource.obtenerUltimaActualizacion(clienteId);

        return _buildResumen(
          cuotas: cuotas,
          isOnline: isOnline,
          ultimaActualizacion: ultimaActualizacion,
          syncExitosa: false,
        );
      }

      return const CronogramaResumenModel(
        cuotas: [],
        estado: CronogramaEstadoDerivado.sinDatos,
      );
    }
  }

  @override
  Future<List<PagoModel>> obtenerPagos() async {
    final clienteId = await _resolveClienteId();
    if (clienteId == null) {
      return const [];
    }

    await localDatasource.limpiarRegistrosVencidos();

    final isOnline = await networkMonitor.isOnline();
    final hasCache = await localDatasource.existeCache(clienteId);

    if (hasCache) {
      final ultimaActualizacion =
          await localDatasource.obtenerUltimaActualizacion(clienteId);
      final cacheExpirada = ultimaActualizacion != null &&
          CronogramaCacheValidator.esCacheExpirada(ultimaActualizacion);

      if (isOnline && cacheExpirada) {
        syncCoordinator.ejecutarSyncUnica(
          _syncKey(clienteId),
          () => _performSync(clienteId),
        );
      }

      return localDatasource.obtenerPagos(clienteId);
    }

    if (!isOnline) {
      return const [];
    }

    try {
      await syncCoordinator.ejecutarSyncUnica(
        _syncKey(clienteId),
        () => _performSync(clienteId),
      );

      return localDatasource.obtenerPagos(clienteId);
    } catch (_) {
      if (await localDatasource.existeCache(clienteId)) {
        return localDatasource.obtenerPagos(clienteId);
      }

      return const [];
    }
  }

  @override
  Future<CronogramaResult> sincronizarCronograma() async {
    final clienteId = await _resolveClienteId();
    if (clienteId == null) {
      return CronogramaResult.failure(
        mensaje: 'No hay sesión activa para sincronizar el cronograma.',
        estado: CronogramaEstadoDerivado.sinDatos,
      );
    }

    final isOnline = await networkMonitor.isOnline();
    final hasCache = await localDatasource.existeCache(clienteId);

    if (!isOnline) {
      if (hasCache) {
        return CronogramaResult.success(
          mensaje: 'Datos disponibles en modo offline.',
          estado: _derivarEstado(
            tieneDatos: true,
            online: false,
            syncExitosa: false,
          ),
        );
      }

      return CronogramaResult.failure(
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

      return CronogramaResult.success(
        mensaje: 'Cronograma sincronizado correctamente.',
        estado: CronogramaEstadoDerivado.actualizado,
      );
    } catch (_) {
      if (hasCache) {
        return CronogramaResult.failure(
          mensaje:
              'No se pudo sincronizar. Se conservan los datos almacenados localmente.',
          estado: _derivarEstado(
            tieneDatos: true,
            online: true,
            syncExitosa: false,
          ),
        );
      }

      return CronogramaResult.failure(
        mensaje: 'Error al sincronizar cronograma.',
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

    final cuotasRaw =
        await remoteDatasource.obtenerCronogramaCuotas(clienteId);
    final pagosRaw = await remoteDatasource.obtenerPagos(clienteId);

    final cuotas = CronogramaHardening.prepararCuotasParaCache(cuotasRaw);
    final pagos = CronogramaHardening.prepararPagosParaCache(pagosRaw);

    await localDatasource.guardarCronograma(
      clienteId: clienteId,
      cuotas: cuotas,
    );

    await localDatasource.guardarPagos(
      clienteId: clienteId,
      pagos: pagos,
    );
  }

  CronogramaResumenModel _buildResumen({
    required List<CuotaModel> cuotas,
    required bool isOnline,
    required DateTime? ultimaActualizacion,
    bool syncExitosa = true,
  }) {
    final tieneDatos = cuotas.isNotEmpty;
    final cacheValida = ultimaActualizacion != null &&
        CronogramaCacheValidator.esCacheValida(ultimaActualizacion);

    final estado = CronogramaMapper.derivarEstado(
      CronogramaDerivacionInput(
        online: isOnline,
        tieneDatos: tieneDatos,
        syncExitosa: !tieneDatos || (syncExitosa && cacheValida),
        errorSync: false,
      ),
    );

    return CronogramaResumenModel(
      cuotas: cuotas,
      estado: estado,
    );
  }

  Future<String?> _resolveClienteId() async {
    final sesion = await authRepository.obtenerSesion();
    return sesion?.clienteId;
  }

  String _syncKey(String clienteId) => 'cronograma_sync_$clienteId';

  CronogramaEstadoDerivado _derivarEstado({
    required bool tieneDatos,
    required bool online,
    required bool syncExitosa,
    bool errorSync = false,
  }) {
    return CronogramaMapper.derivarEstado(
      CronogramaDerivacionInput(
        online: online,
        tieneDatos: tieneDatos,
        syncExitosa: syncExitosa,
        errorSync: errorSync,
      ),
    );
  }
}
