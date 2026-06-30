import 'package:sqflite/sqflite.dart';

abstract final class CreditoLocalMigration {
  static const tableCreditosCache = 'creditos_cache';

  static Future<void> createCreditosCacheTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableCreditosCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
