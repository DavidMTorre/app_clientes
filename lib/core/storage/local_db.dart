import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/auth/data/migrations/auth_local_migration.dart';
import '../../features/creditos/data/migrations/credito_local_migration.dart';
import '../../features/dashboard/data/migrations/dashboard_local_migration.dart';
import '../../features/cronograma/data/migrations/cronograma_local_migration.dart';
import '../../features/notificaciones/data/migrations/notificacion_local_migration.dart';
import '../../features/ofertas/data/migrations/oferta_local_migration.dart';
import '../../features/perfil/data/migrations/perfil_local_migration.dart';

class LocalDb {
  static const databaseVersion = 9;
  static const _databaseName = 'santander_clientes.db';

  Database? _database;

  Database? get database => _database;

  Future<void> onCreate(Database db, int version) async {
    await AuthLocalMigration.createClienteSesionLocalTable(db);
    await DashboardLocalMigration.createDashboardCacheTable(db);
    await CreditoLocalMigration.createCreditosCacheTable(db);
    await NotificacionLocalMigration.createNotificacionesTables(db);
    await CronogramaLocalMigration.createCronogramaCacheTables(db);
    await OfertaLocalMigration.createOfertasCacheTables(db);
    await PerfilLocalMigration.createPerfilCacheTables(db);
  }

  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await AuthLocalMigration.createClienteSesionLocalTable(db);
    }

    if (oldVersion < 3) {
      await AuthLocalMigration.migrateToV3(db);
    }

    if (oldVersion < 4) {
      await DashboardLocalMigration.createDashboardCacheTable(db);
    }

    if (oldVersion < 5) {
      await CreditoLocalMigration.createCreditosCacheTable(db);
    }

    if (oldVersion < 6) {
      await NotificacionLocalMigration.createNotificacionesTables(db);
    }

    if (oldVersion < 7) {
      await CronogramaLocalMigration.createCronogramaCacheTables(db);
    }

    if (oldVersion < 8) {
      await OfertaLocalMigration.createOfertasCacheTables(db);
    }

    if (oldVersion < 9) {
      await PerfilLocalMigration.createPerfilCacheTables(db);
    }
  }

  Future<void> init() async {
    if (_database != null) {
      return;
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final dbPath = join(documentsDirectory.path, _databaseName);

    _database = await openDatabase(
      dbPath,
      version: databaseVersion,
      onCreate: onCreate,
      onUpgrade: onUpgrade,
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
