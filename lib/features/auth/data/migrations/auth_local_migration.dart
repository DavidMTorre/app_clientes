import 'package:sqflite/sqflite.dart';

import '../../domain/session_validator.dart';

abstract final class AuthLocalMigration {
  static const tableClienteSesionLocal = 'cliente_sesion_local';

  static Future<void> createClienteSesionLocalTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableClienteSesionLocal (
        cliente_id TEXT PRIMARY KEY,
        usuario TEXT NOT NULL,
        token_sesion TEXT NOT NULL,
        fecha_login TEXT NOT NULL,
        recordarme INTEGER NOT NULL DEFAULT 0,
        fecha_expiracion TEXT NOT NULL,
        ultimo_login TEXT
      )
    ''');
  }

  static Future<void> migrateToV3(Database db) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info($tableClienteSesionLocal)',
    );
    final columnNames = columns
        .map((column) => column['name'] as String)
        .toSet();

    if (!columnNames.contains('fecha_expiracion')) {
      await db.execute('''
        ALTER TABLE $tableClienteSesionLocal
        ADD COLUMN fecha_expiracion TEXT
      ''');
    }

    if (!columnNames.contains('ultimo_login')) {
      await db.execute('''
        ALTER TABLE $tableClienteSesionLocal
        ADD COLUMN ultimo_login TEXT
      ''');
    }

    await _backfillExpirationDates(db);
  }

  static Future<void> _backfillExpirationDates(Database db) async {
    final rows = await db.query(AuthLocalMigration.tableClienteSesionLocal);

    for (final row in rows) {
      final clienteId = row['cliente_id'] as String;
      final fechaLogin = DateTime.parse(row['fecha_login'] as String);
      final recordarme = (row['recordarme'] as int) == 1;
      final fechaExpiracion = row['fecha_expiracion'] as String?;

      if (fechaExpiracion != null && fechaExpiracion.isNotEmpty) {
        continue;
      }

      await db.update(
        tableClienteSesionLocal,
        {
          'fecha_expiracion': SessionValidator.calculateExpiration(
            fechaLogin,
            recordarme,
          ).toIso8601String(),
        },
        where: 'cliente_id = ?',
        whereArgs: [clienteId],
      );
    }
  }
}
