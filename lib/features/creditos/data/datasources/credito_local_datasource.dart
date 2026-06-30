import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/local_db.dart';
import '../../domain/credito_constants.dart';
import '../../domain/models/credito_model.dart';
import '../migrations/credito_local_migration.dart';
import '../models/credito_mapper_data.dart';

class CreditoLocalDatasource {
  CreditoLocalDatasource(this._localDb);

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
      const Duration(days: CreditoConstants.cacheRetentionDays),
    );

    await db.delete(
      CreditoLocalMigration.tableCreditosCache,
      where: 'ultima_actualizacion < ?',
      whereArgs: [cutoff.toIso8601String()],
    );
  }

  Future<void> guardarCreditos({
    required String clienteId,
    required List<Map<String, dynamic>> creditos,
    bool pendienteSync = false,
  }) async {
    await limpiarRegistrosVencidos();

    final db = await _database();
    final now = DateTime.now();

    await db.insert(
      CreditoLocalMigration.tableCreditosCache,
      {
        'cliente_id': clienteId,
        'payload_json': CreditoMapperData.encodeCreditos(creditos),
        'ultima_actualizacion': now.toIso8601String(),
        'pendiente_sync': pendienteSync ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CreditoModel>> obtenerCreditos(String clienteId) async {
    final creditosRaw = await _obtenerCreditosRaw(clienteId);
    if (creditosRaw == null) {
      return const [];
    }

    return CreditoMapperData.toCreditoModels(creditosRaw);
  }

  Future<void> actualizarCreditoEnCache({
    required String clienteId,
    required Map<String, dynamic> credito,
  }) async {
    final creditos = List<Map<String, dynamic>>.from(
      await _obtenerCreditosRaw(clienteId) ?? const [],
    );

    final creditoId = credito['id'] as String;
    final index = creditos.indexWhere((item) => item['id'] == creditoId);

    if (index >= 0) {
      creditos[index] = credito;
    } else {
      creditos.add(credito);
    }

    await guardarCreditos(clienteId: clienteId, creditos: creditos);
  }

  Future<List<Map<String, dynamic>>?> _obtenerCreditosRaw(
    String clienteId,
  ) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final rows = await db.query(
      CreditoLocalMigration.tableCreditosCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final payloadJson = rows.first['payload_json'] as String;
    return CreditoMapperData.decodeCreditos(payloadJson);
  }

  Future<List<Map<String, dynamic>>?> obtenerCreditosRaw(String clienteId) {
    return _obtenerCreditosRaw(clienteId);
  }

  Future<DateTime?> obtenerUltimaActualizacion(String clienteId) async {
    final db = await _database();

    final rows = await db.query(
      CreditoLocalMigration.tableCreditosCache,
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

  Future<bool> existeCache(String clienteId) async {
    final db = await _database();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS count
      FROM ${CreditoLocalMigration.tableCreditosCache}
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
      CreditoLocalMigration.tableCreditosCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
    );
  }
}
