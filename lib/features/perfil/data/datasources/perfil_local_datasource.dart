import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/local_db.dart';
import '../../domain/models/dispositivo_cliente_model.dart';
import '../../domain/perfil_constants.dart';
import '../../domain/models/perfil_cliente_model.dart';
import '../migrations/perfil_local_migration.dart';
import '../models/perfil_mapper_data.dart';

class PerfilLocalDatasource {
  PerfilLocalDatasource(this._localDb);

  final LocalDb _localDb;

  Future<Database> _database() async {
    if (_localDb.database == null) {
      await _localDb.init();
    }

    return _localDb.database!;
  }

  Future<void> limpiarRegistrosVencidos({DateTime? now}) async {
    final db = await _database();
    final cutoff = _calcularCutoffRetencion(now: now);

    await db.delete(
      PerfilLocalMigration.tablePerfilCache,
      where: 'ultima_actualizacion < ?',
      whereArgs: [cutoff.toIso8601String()],
    );

    await db.delete(
      PerfilLocalMigration.tableClienteDispositivosCache,
      where: 'ultima_actualizacion < ?',
      whereArgs: [cutoff.toIso8601String()],
    );
  }

  Future<void> guardarPerfil({
    required String clienteId,
    required Map<String, dynamic>? perfil,
    bool pendienteSync = false,
  }) async {
    await limpiarRegistrosVencidos();

    final db = await _database();
    final now = DateTime.now();

    await db.insert(
      PerfilLocalMigration.tablePerfilCache,
      {
        'cliente_id': clienteId,
        'payload_json': PerfilMapperData.encodePerfil(perfil),
        'ultima_actualizacion': now.toIso8601String(),
        'pendiente_sync': pendienteSync ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> guardarDispositivos({
    required String clienteId,
    required List<Map<String, dynamic>> dispositivos,
    bool pendienteSync = false,
  }) async {
    await limpiarRegistrosVencidos();

    final db = await _database();
    final now = DateTime.now();
    final dispositivosLimitados = _limitarDispositivos(dispositivos);

    await db.insert(
      PerfilLocalMigration.tableClienteDispositivosCache,
      {
        'cliente_id': clienteId,
        'payload_json':
            PerfilMapperData.encodeDispositivos(dispositivosLimitados),
        'ultima_actualizacion': now.toIso8601String(),
        'pendiente_sync': pendienteSync ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<PerfilClienteModel?> obtenerPerfil(String clienteId) async {
    await limpiarRegistrosVencidos();

    final perfilRaw = await obtenerPerfilRaw(clienteId);
    if (perfilRaw == null) {
      return null;
    }

    return PerfilMapperData.toPerfilClienteModel(perfilRaw);
  }

  Future<List<DispositivoClienteModel>> obtenerDispositivos(
    String clienteId,
  ) async {
    await limpiarRegistrosVencidos();

    final dispositivosRaw = await obtenerDispositivosRaw(clienteId);
    if (dispositivosRaw == null) {
      return const [];
    }

    return PerfilMapperData.toDispositivoClienteModels(dispositivosRaw);
  }

  Future<DateTime?> obtenerUltimaActualizacion(String clienteId) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final perfilRows = await db.query(
      PerfilLocalMigration.tablePerfilCache,
      columns: ['ultima_actualizacion'],
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    final dispositivosRows = await db.query(
      PerfilLocalMigration.tableClienteDispositivosCache,
      columns: ['ultima_actualizacion'],
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    DateTime? ultimaPerfil;
    DateTime? ultimaDispositivos;

    if (perfilRows.isNotEmpty) {
      ultimaPerfil = DateTime.tryParse(
        perfilRows.first['ultima_actualizacion'] as String,
      );
    }

    if (dispositivosRows.isNotEmpty) {
      ultimaDispositivos = DateTime.tryParse(
        dispositivosRows.first['ultima_actualizacion'] as String,
      );
    }

    if (ultimaPerfil == null) {
      return ultimaDispositivos;
    }

    if (ultimaDispositivos == null) {
      return ultimaPerfil;
    }

    return ultimaPerfil.isAfter(ultimaDispositivos)
        ? ultimaPerfil
        : ultimaDispositivos;
  }

  Future<bool> existeCache(String clienteId) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final result = await db.rawQuery(
      '''
      SELECT (
        (SELECT COUNT(*) FROM ${PerfilLocalMigration.tablePerfilCache} WHERE cliente_id = ?) +
        (SELECT COUNT(*) FROM ${PerfilLocalMigration.tableClienteDispositivosCache} WHERE cliente_id = ?)
      ) AS count
      ''',
      [clienteId, clienteId],
    );

    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  Future<void> eliminarCache(String clienteId) async {
    final db = await _database();

    await db.delete(
      PerfilLocalMigration.tablePerfilCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
    );

    await db.delete(
      PerfilLocalMigration.tableClienteDispositivosCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
    );
  }

  Future<Map<String, dynamic>?> obtenerPerfilRaw(String clienteId) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final rows = await db.query(
      PerfilLocalMigration.tablePerfilCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final payloadJson = rows.first['payload_json'] as String;
    return PerfilMapperData.decodePerfil(payloadJson);
  }

  Future<List<Map<String, dynamic>>?> obtenerDispositivosRaw(
    String clienteId,
  ) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final rows = await db.query(
      PerfilLocalMigration.tableClienteDispositivosCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final payloadJson = rows.first['payload_json'] as String;
    return PerfilMapperData.decodeDispositivos(payloadJson);
  }

  static DateTime _calcularCutoffRetencion({DateTime? now}) {
    return (now ?? DateTime.now()).subtract(
      const Duration(days: PerfilConstants.cacheRetentionDays),
    );
  }

  static List<Map<String, dynamic>> _limitarDispositivos(
    List<Map<String, dynamic>> dispositivos,
  ) {
    if (dispositivos.length <= PerfilConstants.maxVisibleDispositivos) {
      return dispositivos;
    }

    return dispositivos
        .take(PerfilConstants.maxVisibleDispositivos)
        .toList(growable: false);
  }
}
