import 'package:sqflite/sqflite.dart';

abstract final class NotificacionLocalMigration {
  static const tableNotificacionesCache = 'notificaciones_cache';
  static const tableNotificacionesPendientes = 'notificaciones_pendientes';
  static const tableDispositivoLocal = 'dispositivo_local';

  static Future<void> createNotificacionesTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableNotificacionesCache (
        id TEXT PRIMARY KEY,
        cliente_id TEXT NOT NULL,
        titulo TEXT NOT NULL,
        mensaje TEXT NOT NULL,
        leida INTEGER NOT NULL DEFAULT 0,
        fecha_envio TEXT NOT NULL,
        ultima_actualizacion TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableNotificacionesPendientes (
        id TEXT PRIMARY KEY,
        tipo_operacion TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        fecha_creacion TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableDispositivoLocal (
        cliente_id TEXT PRIMARY KEY,
        token_fcm TEXT NOT NULL,
        plataforma TEXT NOT NULL,
        activo INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }
}
