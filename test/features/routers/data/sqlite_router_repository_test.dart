import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/data/app_database.dart';
import 'package:mikrotik_network_manager/features/routers/data/sqlite_router_repository.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database database;
  late SqliteRouterRepository repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    repository = SqliteRouterRepository(database);
  });

  tearDown(() => database.close());

  test('stores and reloads router metadata', () async {
    final saved = await repository.add(
      const RouterProfile(
        name: 'Office',
        address: '192.168.88.1',
        apiPort: 8728,
        username: 'admin',
      ),
    );

    final loaded = await repository.getAll();

    expect(saved.id, isNotNull);
    expect(loaded, hasLength(1));
    expect(loaded.single.id, saved.id);
    expect(loaded.single.name, 'Office');
    expect(loaded.single.address, '192.168.88.1');
    expect(loaded.single.apiPort, 8728);
    expect(loaded.single.username, 'admin');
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
}
