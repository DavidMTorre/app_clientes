import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/local_db.dart';
import '../../domain/models/cliente_sesion_model.dart';
import '../../domain/session_validator.dart';
import '../migrations/auth_local_migration.dart';
import '../models/cliente_auth_mapper_data.dart';

class LocalSessionRecord {
  const LocalSessionRecord({
    required this.sesion,
    required this.fechaExpiracion,
    this.ultimoLogin,
  });

  final ClienteSesionModel sesion;
  final DateTime fechaExpiracion;
  final DateTime? ultimoLogin;
}

class AuthLocalDatasource {
  AuthLocalDatasource(this._localDb);

  final LocalDb _localDb;

  Future<Database> _database() async {
    if (_localDb.database == null) {
      await _localDb.init();
    }

    return _localDb.database!;
  }

  Future<void> guardarSesion(
    ClienteSesionModel sesion, {
    DateTime? ultimoLogin,
  }) async {
    final db = await _database();

    await db.insert(
      AuthLocalMigration.tableClienteSesionLocal,
      ClienteAuthMapperData.sesionToLocalMap(
        sesion,
        ultimoLogin: ultimoLogin,
      ),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<LocalSessionRecord?> obtenerSesionLocal() async {
    final db = await _database();

    final rows = await db.query(
      AuthLocalMigration.tableClienteSesionLocal,
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final row = rows.first;
    final sesion = ClienteAuthMapperData.sesionFromLocalMap(row);
    final fechaExpiracion = ClienteAuthMapperData.fechaExpiracionFromLocalMap(
          row,
        ) ??
        SessionValidator.calculateExpiration(
          sesion.fechaLogin,
          sesion.recordarme,
        );

    return LocalSessionRecord(
      sesion: sesion,
      fechaExpiracion: fechaExpiracion,
      ultimoLogin: ClienteAuthMapperData.ultimoLoginFromLocalMap(row),
    );
  }

  Future<ClienteSesionModel?> obtenerSesion() async {
    final record = await obtenerSesionLocal();
    return record?.sesion;
  }

  Future<void> eliminarSesion() async {
    final db = await _database();

    await db.delete(AuthLocalMigration.tableClienteSesionLocal);
  }

  Future<bool> tieneSesion() async {
    final db = await _database();

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM ${AuthLocalMigration.tableClienteSesionLocal}',
    );

    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  Future<bool> sesionExpirada() async {
    final record = await obtenerSesionLocal();
    if (record == null) {
      return false;
    }

    return SessionValidator.isExpiredByDate(record.fechaExpiracion);
  }
}
