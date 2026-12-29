import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/data/app_database.dart';
import 'package:mikrotik_network_manager/features/routers/data/sqlite_router_repository.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory directory;
  late Database database;
  late SqliteRouterRepository repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('mikrotik-router-test-');
    database = await AppDatabase.open(
      path: p.join(directory.path, 'routers.db'),
    );
    repository = SqliteRouterRepository(database);
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  test('retains router metadata after closing and reopening SQLite', () async {
    await repository.add(
      const RouterProfile(
        name: 'Office',
        address: '192.168.88.1',
        apiPort: 8728,
        username: 'admin',
      ),
    );
    await database.close();

    database = await AppDatabase.open(
      path: p.join(directory.path, 'routers.db'),
    );
    repository = SqliteRouterRepository(database);
    final loaded = await repository.getAll();

    expect(loaded, hasLength(1));
    expect(loaded.single.name, 'Office');
    expect(loaded.single.address, '192.168.88.1');
    expect(loaded.single.apiPort, 8728);
    expect(loaded.single.username, 'admin');
    expect(loaded.single.useTls, isFalse);
    expect(loaded.single.isConnectionVerified, isFalse);
  });

  test('enforces unique endpoint regardless of address casing', () async {
    await repository.add(
      const RouterProfile(
        name: 'Office',
        address: 'Router.Local',
        apiPort: 8728,
        username: 'admin',
      ),
    );

    await expectLater(
      repository.add(
        const RouterProfile(
          name: 'Office duplicate',
          address: 'router.local',
          apiPort: 8728,
          username: 'admin',
        ),
      ),
      throwsA(isA<DuplicateRouterException>()),
    );
    expect(await repository.getAll(), hasLength(1));
  });

  test('persists the explicit API-SSL setting', () async {
    await repository.add(
      const RouterProfile(
        name: 'TLS router',
        address: '192.168.88.2',
        apiPort: 8729,
        username: 'admin',
        useTls: true,
      ),
    );
    final loaded = await repository.getAll();
    expect(loaded.single.useTls, isTrue);
  });

  test(
    'upgrades a version-one database with TLS disabled by default',
    () async {
      final legacyPath = p.join(directory.path, 'legacy.db');
      final legacy = await databaseFactoryFfi.openDatabase(
        legacyPath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
            CREATE TABLE routers (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL, address TEXT NOT NULL,
              api_port INTEGER NOT NULL, username TEXT NOT NULL
            )
          ''');
            await db.insert('routers', {
              'name': 'Legacy',
              'address': '192.168.88.3',
              'api_port': 8728,
              'username': 'admin',
            });
          },
        ),
      );
      await legacy.close();
      final upgraded = await AppDatabase.open(path: legacyPath);
      final rows = await upgraded.query('routers');
      expect(rows.single['use_tls'], 0);
      await upgraded.close();
    },
  );

  test('removes metadata by its persisted ID', () async {
    final router = await repository.add(
      const RouterProfile(
        name: 'Office',
        address: '192.168.88.1',
        apiPort: 8728,
        username: 'admin',
      ),
    );

    await repository.remove(router.id!);

    expect(await repository.getAll(), isEmpty);
  });
}
