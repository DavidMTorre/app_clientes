import 'package:sqflite/sqflite.dart';



import '../../../../core/storage/local_db.dart';

import '../../domain/cronograma_hardening.dart';

import '../../domain/models/cuota_model.dart';

import '../../domain/models/pago_model.dart';

import '../migrations/cronograma_local_migration.dart';

import '../models/cronograma_mapper_data.dart';



class CronogramaLocalDatasource {

  CronogramaLocalDatasource(this._localDb);



  final LocalDb _localDb;



  Future<Database> _database() async {

    if (_localDb.database == null) {

      await _localDb.init();

    }



    return _localDb.database!;

  }



  Future<void> limpiarRegistrosVencidos({DateTime? now}) async {

    final db = await _database();

    final cutoff = CronogramaHardening.calcularCutoffRetencion(now: now);



    await db.delete(

      CronogramaLocalMigration.tableCronogramaCache,

      where: 'ultima_actualizacion < ?',

      whereArgs: [cutoff.toIso8601String()],

    );



    await db.delete(

      CronogramaLocalMigration.tablePagosCache,

      where: 'ultima_actualizacion < ?',

      whereArgs: [cutoff.toIso8601String()],

    );

  }



  Future<void> guardarCronograma({

    required String clienteId,

    required List<Map<String, dynamic>> cuotas,

    bool pendienteSync = false,

  }) async {

    await limpiarRegistrosVencidos();



    final db = await _database();

    final now = DateTime.now();



    await db.insert(

      CronogramaLocalMigration.tableCronogramaCache,

      {

        'cliente_id': clienteId,

        'payload_json': CronogramaMapperData.encodeCuotas(cuotas),

        'ultima_actualizacion': now.toIso8601String(),

        'pendiente_sync': pendienteSync ? 1 : 0,

      },

      conflictAlgorithm: ConflictAlgorithm.replace,

    );

  }



  Future<List<CuotaModel>> obtenerCronograma(String clienteId) async {

    final cuotasRaw = await _obtenerCuotasRaw(clienteId);

    if (cuotasRaw == null) {

      return const [];

    }



    return CronogramaMapperData.toCuotaModels(cuotasRaw);

  }



  Future<void> guardarPagos({

    required String clienteId,

    required List<Map<String, dynamic>> pagos,

    bool pendienteSync = false,

  }) async {

    await limpiarRegistrosVencidos();



    final db = await _database();

    final now = DateTime.now();



    await db.insert(

      CronogramaLocalMigration.tablePagosCache,

      {

        'cliente_id': clienteId,

        'payload_json': CronogramaMapperData.encodePagos(pagos),

        'ultima_actualizacion': now.toIso8601String(),

        'pendiente_sync': pendienteSync ? 1 : 0,

      },

      conflictAlgorithm: ConflictAlgorithm.replace,

    );

  }



  Future<List<PagoModel>> obtenerPagos(String clienteId) async {

    final pagosRaw = await _obtenerPagosRaw(clienteId);

    if (pagosRaw == null) {

      return const [];

    }



    return CronogramaMapperData.toPagoModels(pagosRaw);

  }



  Future<DateTime?> obtenerUltimaActualizacion(String clienteId) async {

    await limpiarRegistrosVencidos();



    final db = await _database();



    final cronogramaRows = await db.query(

      CronogramaLocalMigration.tableCronogramaCache,

      columns: ['ultima_actualizacion'],

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

      limit: 1,

    );



    final pagosRows = await db.query(

      CronogramaLocalMigration.tablePagosCache,

      columns: ['ultima_actualizacion'],

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

      limit: 1,

    );



    DateTime? ultimaCronograma;

    DateTime? ultimaPagos;



    if (cronogramaRows.isNotEmpty) {

      ultimaCronograma = DateTime.tryParse(

        cronogramaRows.first['ultima_actualizacion'] as String,

      );

    }



    if (pagosRows.isNotEmpty) {

      ultimaPagos = DateTime.tryParse(

        pagosRows.first['ultima_actualizacion'] as String,

      );

    }



    if (ultimaCronograma == null) {

      return ultimaPagos;

    }



    if (ultimaPagos == null) {

      return ultimaCronograma;

    }



    return ultimaCronograma.isAfter(ultimaPagos)

        ? ultimaCronograma

        : ultimaPagos;

  }



  Future<bool> existeCache(String clienteId) async {

    await limpiarRegistrosVencidos();



    final db = await _database();



    final result = await db.rawQuery(

      '''

      SELECT COUNT(*) AS count

      FROM ${CronogramaLocalMigration.tableCronogramaCache}

      WHERE cliente_id = ?

      ''',

      [clienteId],

    );



    final count = Sqflite.firstIntValue(result) ?? 0;

    return count > 0;

  }



  Future<void> eliminarCache(String clienteId) async {

    final db = await _database();



    await db.delete(

      CronogramaLocalMigration.tableCronogramaCache,

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

    );



    await db.delete(

      CronogramaLocalMigration.tablePagosCache,

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

    );

  }



  Future<List<Map<String, dynamic>>?> _obtenerCuotasRaw(String clienteId) async {

    await limpiarRegistrosVencidos();



    final db = await _database();



    final rows = await db.query(

      CronogramaLocalMigration.tableCronogramaCache,

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

      limit: 1,

    );



    if (rows.isEmpty) {

      return null;

    }



    final payloadJson = rows.first['payload_json'] as String;

    return CronogramaMapperData.decodeCuotas(payloadJson);

  }



  Future<List<Map<String, dynamic>>?> _obtenerPagosRaw(String clienteId) async {

    await limpiarRegistrosVencidos();



    final db = await _database();



    final rows = await db.query(

      CronogramaLocalMigration.tablePagosCache,

      where: 'cliente_id = ?',

      whereArgs: [clienteId],

      limit: 1,

    );



    if (rows.isEmpty) {

      return null;

    }



    final payloadJson = rows.first['payload_json'] as String;

    return CronogramaMapperData.decodePagos(payloadJson);

  }

}


