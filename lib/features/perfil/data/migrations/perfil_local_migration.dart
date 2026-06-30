import 'package:sqflite/sqflite.dart';

abstract final class PerfilLocalMigration {
  static const tablePerfilCache = 'perfil_cache';
  static const tableClienteDispositivosCache = 'cliente_dispositivos_cache';

  static Future<void> createPerfilCacheTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tablePerfilCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableClienteDispositivosCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
