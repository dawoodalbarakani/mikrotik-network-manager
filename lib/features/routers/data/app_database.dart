import 'package:sqflite_common_ffi/sqflite_ffi.dart';

abstract final class AppDatabase {
  static const schemaVersion = 2;
  static const routersTable = 'routers';

  static Future<Database> open({required String path}) {
    return databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE $routersTable (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              address TEXT NOT NULL,
              api_port INTEGER NOT NULL CHECK (api_port BETWEEN 1 AND 65535),
              username TEXT NOT NULL,
              use_tls INTEGER NOT NULL DEFAULT 0 CHECK (use_tls IN (0, 1))
            )
          ''');
          await database.execute('''
            CREATE UNIQUE INDEX idx_routers_endpoint
            ON $routersTable (address COLLATE NOCASE, api_port)
          ''');
        },
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await database.execute('''
              ALTER TABLE $routersTable
              ADD COLUMN use_tls INTEGER NOT NULL DEFAULT 0
              CHECK (use_tls IN (0, 1))
            ''');
          }
        },
      ),
    );
  }
}
