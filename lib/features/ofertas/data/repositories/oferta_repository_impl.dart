import '../../../../core/network/network_monitor.dart';
import '../../../auth/domain/services/cliente_auth_repository.dart';
import '../../domain/models/credito_preaprobado_model.dart';
import '../../domain/models/oferta_estado_derivado.dart';
import '../../domain/models/oferta_model.dart';
import '../../domain/models/oferta_result.dart';
import '../../domain/models/ofertas_resumen_model.dart';
import '../../domain/oferta_cache_validator.dart';
import '../../domain/services/oferta_mapper.dart';
import '../../domain/services/oferta_repository.dart';
import '../datasources/oferta_local_datasource.dart';
import '../datasources/oferta_remote_datasource.dart';
import '../oferta_sync_coordinator.dart';

class OfertaRepositoryImpl implements OfertaRepository {
  OfertaRepositoryImpl({
    required this.localDatasource,
    required this.remoteDatasource,
    required this.networkMonitor,
    required this.authRepository,
    OfertaSyncCoordinator? syncCoordinator,
  }) : syncCoordinator = syncCoordinator ?? OfertaSyncCoordinator();

  final OfertaLocalDatasource localDatasource;
  final OfertaRemoteDatasource remoteDatasource;
  final NetworkMonitor networkMonitor;
  final ClienteAuthRepository authRepository;
  final OfertaSyncCoordinator syncCoordinator;

  static const _resumenVacio = OfertasResumenModel(
    ofertas: [],
    creditosPreaprobados: [],
    estado: OfertaEstadoDerivado.sinDatos,
  );

  @override
  Future<OfertasResumenModel> obtenerOfertas() async {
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
          OfertaCacheValidator.esCacheExpirada(ultimaActualizacion);

      if (isOnline && cacheExpirada) {
        syncCoordinator.ejecutarSyncUnica(
          _syncKey(clienteId),
          () => _performSync(clienteId),
        );
      }

      final ofertas = await localDatasource.obtenerOfertas(clienteId);
      final creditosPreaprobados =
          await localDatasource.obtenerPreaprobados(clienteId);

      return _buildResumen(
        ofertas: ofertas,
        creditosPreaprobados: creditosPreaprobados,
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

      final ofertas = await localDatasource.obtenerOfertas(clienteId);
      final creditosPreaprobados =
          await localDatasource.obtenerPreaprobados(clienteId);
      final ultimaActualizacion =
          await localDatasource.obtenerUltimaActualizacion(clienteId);

      return _buildResumen(
        ofertas: ofertas,
        creditosPreaprobados: creditosPreaprobados,
        isOnline: isOnline,
        ultimaActualizacion: ultimaActualizacion,
        syncExitosa: true,
      );
    } catch (_) {
      if (await localDatasource.existeCache(clienteId)) {
        final ofertas = await localDatasource.obtenerOfertas(clienteId);
        final creditosPreaprobados =
            await localDatasource.obtenerPreaprobados(clienteId);
        final ultimaActualizacion =
            await localDatasource.obtenerUltimaActualizacion(clienteId);

        return _buildResumen(
          ofertas: ofertas,
          creditosPreaprobados: creditosPreaprobados,
          isOnline: isOnline,
          ultimaActualizacion: ultimaActualizacion,
          syncExitosa: false,
        );
      }

      return _resumenVacio;
    }
  }

  @override
  Future<OfertaResult> sincronizarOfertas() async {
    final clienteId = await _resolveClienteId();
    if (clienteId == null) {
      return OfertaResult.failure(
        mensaje: 'No hay sesión activa para sincronizar ofertas.',
        estado: OfertaEstadoDerivado.sinDatos,
      );
    }

    await localDatasource.limpiarRegistrosVencidos();

    final isOnline = await networkMonitor.isOnline();
    final hasCache = await localDatasource.existeCache(clienteId);

    if (!isOnline) {
      if (hasCache) {
        return OfertaResult.success(
          mensaje: 'Datos disponibles en modo offline.',
          estado: _derivarEstado(
            tieneDatos: true,
            online: false,
            syncExitosa: false,
          ),
        );
      }

      return OfertaResult.failure(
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

      return OfertaResult.success(
        mensaje: 'Ofertas sincronizadas correctamente.',
        estado: OfertaEstadoDerivado.actualizado,
      );
    } catch (_) {
      if (hasCache) {
        return OfertaResult.failure(
          mensaje:
              'No se pudo sincronizar. Se conservan los datos almacenados localmente.',
          estado: _derivarEstado(
            tieneDatos: true,
            online: true,
            syncExitosa: false,
          ),
        );
      }

      return OfertaResult.failure(
        mensaje: 'Error al sincronizar ofertas.',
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

  Future<void> _performSync(String clienteId) async {
    await localDatasource.limpiarRegistrosVencidos();

    final ofertasRaw = await remoteDatasource.obtenerOfertas(clienteId);
    final preaprobadosRaw =
        await remoteDatasource.obtenerPreaprobados(clienteId);

    await localDatasource.guardarOfertas(
      clienteId: clienteId,
      ofertas: ofertasRaw,
    );

    await localDatasource.guardarPreaprobados(
      clienteId: clienteId,
      preaprobados: preaprobadosRaw,
    );
  }

  OfertasResumenModel _buildResumen({
    required List<OfertaModel> ofertas,
    required List<CreditoPreaprobadoModel> creditosPreaprobados,
    required bool isOnline,
    required DateTime? ultimaActualizacion,
    bool syncExitosa = true,
  }) {
    final tieneDatos = ofertas.isNotEmpty || creditosPreaprobados.isNotEmpty;
    final cacheValida = OfertaCacheValidator.esCacheValida(ultimaActualizacion);

    final estado = OfertaMapper.derivarEstado(
      OfertaDerivacionInput(
        online: isOnline,
        tieneDatos: tieneDatos,
        syncExitosa: !tieneDatos || (syncExitosa && cacheValida),
        errorSync: false,
      ),
    );

    return OfertasResumenModel(
      ofertas: ofertas,
      creditosPreaprobados: creditosPreaprobados,
      estado: estado,
    );
  }

  Future<String?> _resolveClienteId() async {
    final sesion = await authRepository.obtenerSesion();
    return sesion?.clienteId;
  }

  String _syncKey(String clienteId) => 'oferta_sync_$clienteId';

  OfertaEstadoDerivado _derivarEstado({
    required bool tieneDatos,
    required bool online,
    required bool syncExitosa,
    bool errorSync = false,
  }) {
    return OfertaMapper.derivarEstado(
      OfertaDerivacionInput(
        online: online,
        tieneDatos: tieneDatos,
        syncExitosa: syncExitosa,
        errorSync: errorSync,
      ),
    );
  }
}
