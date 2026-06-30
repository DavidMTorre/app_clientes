import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/local_db.dart';
import '../../domain/models/dashboard_resumen_model.dart';
import '../migrations/dashboard_local_migration.dart';
import '../models/dashboard_mapper_data.dart';

class DashboardLocalDatasource {
  DashboardLocalDatasource(this._localDb);

  final LocalDb _localDb;

  Future<Database> _database() async {
    if (_localDb.database == null) {
      await _localDb.init();
    }

    return _localDb.database!;
  }

  Future<void> guardarDashboard({
    required String clienteId,
    required DashboardResumenModel resumen,
    bool pendienteSync = false,
  }) async {
    final db = await _database();
    final now = DateTime.now();

    await db.insert(
      DashboardLocalMigration.tableDashboardCache,
      {
        'cliente_id': clienteId,
        'payload_json': DashboardMapperData.encodeResumen(resumen),
        'ultima_actualizacion': now.toIso8601String(),
        'pendiente_sync': pendienteSync ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<DashboardResumenModel?> obtenerDashboard(String clienteId) async {
    final db = await _database();

    final rows = await db.query(
      DashboardLocalMigration.tableDashboardCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final payloadJson = rows.first['payload_json'] as String;
    return DashboardMapperData.decodeResumen(payloadJson);
  }

  Future<void> eliminarDashboard(String clienteId) async {
    final db = await _database();

    await db.delete(
      DashboardLocalMigration.tableDashboardCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
    );
  }

  Future<DateTime?> obtenerUltimaActualizacion(String clienteId) async {
    final db = await _database();

    final rows = await db.query(
      DashboardLocalMigration.tableDashboardCache,
      columns: ['ultima_actualizacion'],
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return DateTime.tryParse(rows.first['ultima_actualizacion'] as String);
  }

  Future<bool> tieneCache(String clienteId) async {
    final db = await _database();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS count
      FROM ${DashboardLocalMigration.tableDashboardCache}
      WHERE cliente_id = ?
      ''',
      [clienteId],
    );

    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }
}
