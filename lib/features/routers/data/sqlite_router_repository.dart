import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../domain/entities/router_profile.dart';
import '../domain/repositories/router_repository.dart';
import 'app_database.dart';

class SqliteRouterRepository implements RouterRepository {
  const SqliteRouterRepository(this._database);

  final Database _database;

  @override
  Future<List<RouterProfile>> getAll() async {
    final rows = await _database.query(
      AppDatabase.routersTable,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<RouterProfile> add(RouterProfile router) async {
    try {
      final id = await _database.insert(AppDatabase.routersTable, {
        'name': router.name,
        'address': router.address,
        'api_port': router.apiPort,
        'username': router.username,
        'use_tls': router.useTls ? 1 : 0,
      });
      return RouterProfile(
        id: id,
        name: router.name,
        address: router.address,
        apiPort: router.apiPort,
        username: router.username,
        useTls: router.useTls,
      );
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const DuplicateRouterException();
      }
      rethrow;
    }
  }

  @override
  Future<void> remove(int id) async {
    await _database.delete(
      AppDatabase.routersTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  RouterProfile _fromRow(Map<String, Object?> row) {
    return RouterProfile(
      id: row['id'] as int,
      name: row['name'] as String,
      address: row['address'] as String,
      apiPort: row['api_port'] as int,
      username: row['username'] as String,
      useTls: (row['use_tls'] as int) == 1,
    );
  }
}
