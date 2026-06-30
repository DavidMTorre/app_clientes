import 'package:sqflite/sqflite.dart';



import '../../../../core/storage/local_db.dart';

import '../../domain/models/dispositivo_cliente_model.dart';

import '../../domain/models/notificacion_model.dart';

import '../../domain/notificacion_constants.dart';

import '../migrations/notificacion_local_migration.dart';

import '../models/notificacion_mapper_data.dart';



class NotificacionLocalDatasource {

  NotificacionLocalDatasource(this._localDb);



  final LocalDb _localDb;



  Future<Database> _database() async {

    if (_localDb.database == null) {

      await _localDb.init();

    }



    return _localDb.database!;

  }



  Future<void> limpiarRegistrosVencidos({DateTime? now}) async {

    final db = await _database();

    final cutoff = (now ?? DateTime.now()).subtract(

      const Duration(days: NotificacionConstants.cacheRetentionDays),

    );



    await db.delete(

      NotificacionLocalMigration.tableNotificacionesCache,

      where: 'ultima_actualizacion < ?',

      whereArgs: [cutoff.toIso8601String()],

    );

  }



  Future<void> guardarNotificaciones({

    required String clienteId,

    required List<Map<String, dynamic>> notificaciones,

  }) async {

    await limpiarRegistrosVencidos();



    final db = await _database();

    final now = DateTime.now();



    await db.transaction((txn) async {

      await txn.delete(

        NotificacionLocalMigration.tableNotificacionesCache,

        where: 'cliente_id = ?',

        whereArgs: [clienteId],

      );



      for (final notificacion in notificaciones) {

        await txn.insert(

          NotificacionLocalMigration.tableNotificacionesCache,

          NotificacionMapperData.mapLocalRow(

            remote: notificacion,

            ultimaActualizacion: now,

          ),

          conflictAlgorithm: ConflictAlgorithm.replace,

        );

      }

    });

  }



  Future<List<NotificacionModel>> obtenerNotificaciones(String clienteId) async {

    await limpiarRegistrosVencidos();



    final db = await _database();



    final rows = await db.query(

      NotificacionLocalMigration.tableNotificacionesCache,

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

      orderBy: 'fecha_envio DESC',

    );



    return rows

        .map((row) => NotificacionMapperData.mapLocal(row))

        .toList(growable: false);

  }



  Future<DateTime?> obtenerUltimaActualizacion(String clienteId) async {

    final db = await _database();



    final result = await db.rawQuery(

      '''

      SELECT MAX(ultima_actualizacion) AS ultima_actualizacion

      FROM ${NotificacionLocalMigration.tableNotificacionesCache}

      WHERE cliente_id = ?

      ''',

      [clienteId],

    );



    if (result.isEmpty || result.first['ultima_actualizacion'] == null) {

      return null;

    }



    return DateTime.tryParse(result.first['ultima_actualizacion'] as String);

  }



  Future<bool> existenNotificaciones(String clienteId) async {

    final db = await _database();



    final result = await db.rawQuery(

      '''

      SELECT COUNT(*) AS count

      FROM ${NotificacionLocalMigration.tableNotificacionesCache}

      WHERE cliente_id = ?

      ''',

      [clienteId],

    );



    final count = Sqflite.firstIntValue(result) ?? 0;

    return count > 0;

  }



  Future<void> marcarComoLeidaLocal({

    required String clienteId,

    required String notificacionId,

  }) async {

    await limpiarRegistrosVencidos();



    final db = await _database();

    final now = DateTime.now().toIso8601String();



    await db.update(

      NotificacionLocalMigration.tableNotificacionesCache,

      {

        'leida': 1,

        'ultima_actualizacion': now,

      },

      where: 'id = ? AND cliente_id = ?',

      whereArgs: [notificacionId, clienteId],

    );

  }



  Future<void> marcarTodasComoLeidasLocal(String clienteId) async {

    await limpiarRegistrosVencidos();



    final db = await _database();

    final now = DateTime.now().toIso8601String();



    await db.update(

      NotificacionLocalMigration.tableNotificacionesCache,

      {

        'leida': 1,

        'ultima_actualizacion': now,

      },

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

    );

  }



  Future<void> encolarMarcarComoLeida({

    required String notificacionId,

    required String clienteId,

  }) async {

    final id = _pendingIdMarcarLeida(notificacionId);

    if (await existeOperacionPendiente(id)) {

      return;

    }



    await guardarOperacionPendiente(

      id: id,

      tipoOperacion: NotificacionMapperData.tipoMarcarLeida,

      payload: {

        'notificacion_id': notificacionId,

        'cliente_id': clienteId,

      },

    );

  }



  Future<void> encolarMarcarTodasComoLeidas({

    required String clienteId,

  }) async {

    final id = _pendingIdMarcarTodas(clienteId);

    if (await existeOperacionPendiente(id)) {

      return;

    }



    await guardarOperacionPendiente(

      id: id,

      tipoOperacion: NotificacionMapperData.tipoMarcarTodas,

      payload: {

        'cliente_id': clienteId,

      },

    );

  }



  Future<bool> existeOperacionPendiente(String id) async {

    final db = await _database();



    final result = await db.rawQuery(

      '''

      SELECT COUNT(*) AS count

      FROM ${NotificacionLocalMigration.tableNotificacionesPendientes}

      WHERE id = ?

      ''',

      [id],

    );



    final count = Sqflite.firstIntValue(result) ?? 0;

    return count > 0;

  }



  Future<void> guardarOperacionPendiente({

    required String id,

    required String tipoOperacion,

    required Map<String, dynamic> payload,

  }) async {

    final db = await _database();



    await db.insert(

      NotificacionLocalMigration.tableNotificacionesPendientes,

      {

        'id': id,

        'tipo_operacion': tipoOperacion,

        'payload_json': NotificacionMapperData.encodePayload(payload),

        'fecha_creacion': DateTime.now().toIso8601String(),

      },

      conflictAlgorithm: ConflictAlgorithm.replace,

    );

  }



  Future<List<Map<String, dynamic>>> obtenerOperacionesPendientes() async {

    final db = await _database();



    return db.query(

      NotificacionLocalMigration.tableNotificacionesPendientes,

      orderBy: 'fecha_creacion ASC',

    );

  }



  Future<void> eliminarOperacionPendiente(String id) async {

    final db = await _database();



    await db.delete(

      NotificacionLocalMigration.tableNotificacionesPendientes,

      where: 'id = ?',

      whereArgs: [id],

    );

  }



  Future<void> guardarDispositivo({

    required String clienteId,

    required String tokenFcm,

    required String plataforma,

    required bool activo,

  }) async {

    final db = await _database();



    await db.insert(

      NotificacionLocalMigration.tableDispositivoLocal,

      {

        'cliente_id': clienteId,

        'token_fcm': tokenFcm,

        'plataforma': plataforma,

        'activo': activo ? 1 : 0,

      },

      conflictAlgorithm: ConflictAlgorithm.replace,

    );

  }



  Future<DispositivoClienteModel?> obtenerDispositivo(String clienteId) async {

    final db = await _database();



    final rows = await db.query(

      NotificacionLocalMigration.tableDispositivoLocal,

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

      limit: 1,

    );



    if (rows.isEmpty) {

      return null;

    }



    final row = rows.first;

    return DispositivoClienteModel(

      id: row['cliente_id'] as String,

      clienteId: row['cliente_id'] as String,

      tokenFcm: row['token_fcm'] as String,

      plataforma: row['plataforma'] as String?,

      activo: (row['activo'] as int?) == 1,

      createdAt: DateTime.now(),

    );

  }



  String _pendingIdMarcarLeida(String notificacionId) =>

      '${NotificacionMapperData.tipoMarcarLeida}_$notificacionId';



  String _pendingIdMarcarTodas(String clienteId) =>

      '${NotificacionMapperData.tipoMarcarTodas}_$clienteId';

}

