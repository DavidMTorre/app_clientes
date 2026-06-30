import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/local_db.dart';
import '../../domain/models/credito_preaprobado_model.dart';
import '../../domain/oferta_constants.dart';
import '../../domain/models/oferta_model.dart';
import '../migrations/oferta_local_migration.dart';
import '../models/oferta_mapper_data.dart';

class OfertaLocalDatasource {
  OfertaLocalDatasource(this._localDb);

  final LocalDb _localDb;

  Future<Database> _database() async {
    if (_localDb.database == null) {
      await _localDb.init();
    }

    return _localDb.database!;
  }

  Future<void> limpiarRegistrosVencidos({DateTime? now}) async {
    final db = await _database();
    final cutoff = _calcularCutoffRetencion(now: now);

    await db.delete(
      OfertaLocalMigration.tableOfertasCache,
      where: 'ultima_actualizacion < ?',
      whereArgs: [cutoff.toIso8601String()],
    );

    await db.delete(
      OfertaLocalMigration.tablePreaprobadosCache,
      where: 'ultima_actualizacion < ?',
      whereArgs: [cutoff.toIso8601String()],
    );
  }

  Future<void> guardarOfertas({
    required String clienteId,
    required List<Map<String, dynamic>> ofertas,
    bool pendienteSync = false,
  }) async {
    await limpiarRegistrosVencidos();

    final db = await _database();
    final now = DateTime.now();
    final ofertasLimitadas = _limitarOfertas(ofertas);

    await db.insert(
      OfertaLocalMigration.tableOfertasCache,
      {
        'cliente_id': clienteId,
        'payload_json': OfertaMapperData.encodeOfertas(ofertasLimitadas),
        'ultima_actualizacion': now.toIso8601String(),
        'pendiente_sync': pendienteSync ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> guardarPreaprobados({
    required String clienteId,
    required List<Map<String, dynamic>> preaprobados,
    bool pendienteSync = false,
  }) async {
    await limpiarRegistrosVencidos();

    final db = await _database();
    final now = DateTime.now();
    final preaprobadosLimitados = _limitarPreaprobados(preaprobados);

    await db.insert(
      OfertaLocalMigration.tablePreaprobadosCache,
      {
        'cliente_id': clienteId,
        'payload_json': OfertaMapperData.encodePreaprobados(preaprobadosLimitados),
        'ultima_actualizacion': now.toIso8601String(),
        'pendiente_sync': pendienteSync ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<OfertaModel>> obtenerOfertas(String clienteId) async {
    await limpiarRegistrosVencidos();

    final ofertasRaw = await obtenerOfertasRaw(clienteId);
    if (ofertasRaw == null) {
      return const [];
    }

    return OfertaMapperData.toOfertaModels(ofertasRaw);
  }

  Future<List<CreditoPreaprobadoModel>> obtenerPreaprobados(
    String clienteId,
  ) async {
    await limpiarRegistrosVencidos();

    final preaprobadosRaw = await obtenerPreaprobadosRaw(clienteId);
    if (preaprobadosRaw == null) {
      return const [];
    }

    return OfertaMapperData.toCreditoPreaprobadoModels(preaprobadosRaw);
  }

  Future<DateTime?> obtenerUltimaActualizacion(String clienteId) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final ofertasRows = await db.query(
      OfertaLocalMigration.tableOfertasCache,
      columns: ['ultima_actualizacion'],
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    final preaprobadosRows = await db.query(
      OfertaLocalMigration.tablePreaprobadosCache,
      columns: ['ultima_actualizacion'],
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    DateTime? ultimaOfertas;
    DateTime? ultimaPreaprobados;

    if (ofertasRows.isNotEmpty) {
      ultimaOfertas = DateTime.tryParse(
        ofertasRows.first['ultima_actualizacion'] as String,
      );
    }

    if (preaprobadosRows.isNotEmpty) {
      ultimaPreaprobados = DateTime.tryParse(
        preaprobadosRows.first['ultima_actualizacion'] as String,
      );
    }

    if (ultimaOfertas == null) {
      return ultimaPreaprobados;
    }

    if (ultimaPreaprobados == null) {
      return ultimaOfertas;
    }

    return ultimaOfertas.isAfter(ultimaPreaprobados)
        ? ultimaOfertas
        : ultimaPreaprobados;
  }

  Future<bool> existeCache(String clienteId) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final result = await db.rawQuery(
      '''
      SELECT (
        (SELECT COUNT(*) FROM ${OfertaLocalMigration.tableOfertasCache} WHERE cliente_id = ?) +
        (SELECT COUNT(*) FROM ${OfertaLocalMigration.tablePreaprobadosCache} WHERE cliente_id = ?)
      ) AS count
      ''',
      [clienteId, clienteId],
    );

    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  Future<void> eliminarCache(String clienteId) async {
    final db = await _database();

    await db.delete(
      OfertaLocalMigration.tableOfertasCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
    );

    await db.delete(
      OfertaLocalMigration.tablePreaprobadosCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
    );
  }

  Future<List<Map<String, dynamic>>?> obtenerOfertasRaw(String clienteId) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final rows = await db.query(
      OfertaLocalMigration.tableOfertasCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final payloadJson = rows.first['payload_json'] as String;
    return OfertaMapperData.decodeOfertas(payloadJson);
  }

  Future<List<Map<String, dynamic>>?> obtenerPreaprobadosRaw(
    String clienteId,
  ) async {
    await limpiarRegistrosVencidos();

    final db = await _database();

    final rows = await db.query(
      OfertaLocalMigration.tablePreaprobadosCache,
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final payloadJson = rows.first['payload_json'] as String;
    return OfertaMapperData.decodePreaprobados(payloadJson);
  }

  static DateTime _calcularCutoffRetencion({DateTime? now}) {
    return (now ?? DateTime.now()).subtract(
      const Duration(days: OfertaConstants.cacheRetentionDays),
    );
  }

  static List<Map<String, dynamic>> _limitarOfertas(
    List<Map<String, dynamic>> ofertas,
  ) {
    if (ofertas.length <= OfertaConstants.maxVisibleOfertas) {
      return ofertas;
    }

    return ofertas
        .take(OfertaConstants.maxVisibleOfertas)
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> _limitarPreaprobados(
    List<Map<String, dynamic>> preaprobados,
  ) {
    if (preaprobados.length <= OfertaConstants.maxVisiblePreaprobados) {
      return preaprobados;
    }

    return preaprobados
        .take(OfertaConstants.maxVisiblePreaprobados)
        .toList(growable: false);
  }
}
