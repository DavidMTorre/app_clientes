import 'package:sqflite/sqflite.dart';

abstract final class OfertaLocalMigration {
  static const tableOfertasCache = 'ofertas_cache';
  static const tablePreaprobadosCache = 'preaprobados_cache';

  static Future<void> createOfertasCacheTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableOfertasCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tablePreaprobadosCache (
        cliente_id TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL,
        pendiente_sync INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
