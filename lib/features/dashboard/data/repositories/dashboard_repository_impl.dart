import '../../../../core/network/network_monitor.dart';
import '../../../auth/domain/services/cliente_auth_repository.dart';
import '../../domain/dashboard_cache_validator.dart';
import '../../domain/models/dashboard_estado_derivado.dart';
import '../../domain/models/dashboard_result.dart';
import '../../domain/models/dashboard_resumen_model.dart';
import '../../domain/services/dashboard_mapper.dart';
import '../../domain/services/dashboard_repository.dart';
import '../dashboard_sync_coordinator.dart';
import '../datasources/dashboard_local_datasource.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required this.localDatasource,
    required this.remoteDatasource,
    required this.networkMonitor,
    required this.authRepository,
    DashboardSyncCoordinator? syncCoordinator,
  }) : syncCoordinator = syncCoordinator ?? DashboardSyncCoordinator();

  final DashboardLocalDatasource localDatasource;
  final DashboardRemoteDatasource remoteDatasource;
  final NetworkMonitor networkMonitor;
  final ClienteAuthRepository authRepository;
  final DashboardSyncCoordinator syncCoordinator;

  @override
  Future<DashboardResumenModel?> obtenerDashboard() async {
    final clienteId = await _resolveClienteId();
    if (clienteId == null) {
      return null;
    }

    final isOnline = await networkMonitor.isOnline();
    final cached = await localDatasource.obtenerDashboard(clienteId);

    if (cached != null) {
      final ultimaActualizacion =
          await localDatasource.obtenerUltimaActualizacion(clienteId);
      final cacheValida = ultimaActualizacion != null &&
          DashboardCacheValidator.esCacheValida(ultimaActualizacion);
      final cacheExpirada = ultimaActualizacion != null &&
          DashboardCacheValidator.esCacheExpirada(ultimaActualizacion);

      final resumen = _applyEstado(
        cached,
        isOnline: isOnline,
        syncExitosa: cacheValida,
        ultimaActualizacion: ultimaActualizacion ?? cached.ultimaActualizacion,
      );

      if (isOnline && cacheExpirada) {
        syncCoordinator.ejecutarSyncUnica(
          _syncKey(clienteId),
          () => _performSync(clienteId),
        );
      }

      return resumen;
    }

    if (!isOnline) {
      return _buildSinDatos();
    }

    try {
      final remote = await syncCoordinator.ejecutarSyncUnica(
        _syncKey(clienteId),
        () => _fetchAndPersist(clienteId),
      );

      return _applyEstado(
        remote,
        isOnline: true,
        syncExitosa: true,
        ultimaActualizacion: remote.ultimaActualizacion,
      );
    } catch (_) {
      return _buildSinDatos();
    }
  }

  @override
  Future<DashboardResult> sincronizarDashboard() async {
    final clienteId = await _resolveClienteId();
    if (clienteId == null) {
      return DashboardResult.failure(
        mensaje: 'No hay sesión activa para sincronizar el dashboard.',
        estado: DashboardEstadoDerivado.sinDatos,
      );
    }

    final isOnline = await networkMonitor.isOnline();
    if (!isOnline) {
      final cached = await localDatasource.obtenerDashboard(clienteId);
      if (cached != null) {
        return DashboardResult.success(
          mensaje: 'Datos disponibles en modo offline.',
          estado: DashboardEstadoDerivado.offline,
        );
      }

      return DashboardResult.failure(
        mensaje: 'Sin conexión y sin datos locales disponibles.',
        estado: DashboardEstadoDerivado.sinDatos,
      );
    }

    try {
      await syncCoordinator.ejecutarSyncUnica(
        _syncKey(clienteId),
        () => _performSync(clienteId),
      );

      return DashboardResult.success(
        mensaje: 'Dashboard sincronizado correctamente.',
      );
    } catch (_) {
      final hasCache = await localDatasource.tieneCache(clienteId);
      if (hasCache) {
        return DashboardResult.failure(
          mensaje:
              'No se pudo sincronizar. Se conservan los datos almacenados localmente.',
          estado: DashboardEstadoDerivado.desactualizado,
        );
      }

      return DashboardResult.failure(
        mensaje: 'Error al sincronizar el dashboard.',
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
    await _fetchAndPersist(clienteId);
  }

  Future<DashboardResumenModel> _fetchAndPersist(String clienteId) async {
    final remote = await remoteDatasource.obtenerDashboard(clienteId);
    await localDatasource.guardarDashboard(
      clienteId: clienteId,
      resumen: remote,
    );
    return remote;
  }

  Future<String?> _resolveClienteId() async {
    final sesion = await authRepository.obtenerSesion();
    return sesion?.clienteId;
  }

  String _syncKey(String clienteId) => 'dashboard_sync_$clienteId';

  DashboardResumenModel _applyEstado(
    DashboardResumenModel resumen, {
    required bool isOnline,
    required bool syncExitosa,
    bool errorSync = false,
    DateTime? ultimaActualizacion,
  }) {
    final estado = DashboardMapper.calcularDesactualizacion(
      DashboardDesactualizacionInput(
        tieneDatos: resumen.tieneDatos,
        online: isOnline,
        syncExitosa: syncExitosa,
        errorSync: errorSync,
        ultimaActualizacion: ultimaActualizacion ?? resumen.ultimaActualizacion,
      ),
    );

    return resumen.copyWith(
      estado: estado,
      ultimaActualizacion: ultimaActualizacion ?? resumen.ultimaActualizacion,
    );
  }

  DashboardResumenModel _buildSinDatos() {
    return DashboardResumenModel(
      cliente: null,
      creditos: const [],
      campanas: const [],
      alertas: const [],
      estado: DashboardEstadoDerivado.sinDatos,
    );
  }
}
