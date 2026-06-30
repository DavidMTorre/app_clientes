import 'package:sqflite/sqflite.dart';

abstract final class CronogramaLocalMigration {
  static const tableCronogramaCache = 'cronograma_cache';
  static const tablePagosCache = 'pagos_cache';

  static Future<void> createCronogramaCacheTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableCronogramaCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tablePagosCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
