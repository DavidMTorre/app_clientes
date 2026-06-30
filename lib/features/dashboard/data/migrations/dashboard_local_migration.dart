import 'package:sqflite/sqflite.dart';

abstract final class DashboardLocalMigration {
  static const tableDashboardCache = 'dashboard_cache';

  static Future<void> createDashboardCacheTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableDashboardCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
