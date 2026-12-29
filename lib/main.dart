// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app/app.dart';
import 'features/routers/data/app_database.dart';
import 'features/routers/data/platform_router_credential_store.dart';
import 'features/routers/data/sqlite_router_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  final supportDirectory = await getApplicationSupportDirectory();
  final database = await AppDatabase.open(
    path: p.join(supportDirectory.path, 'mikrotik_network_manager.db'),
  );

  runApp(
    MikroTikManagerApp(
      routerRepository: SqliteRouterRepository(database),
      routerCredentialStore: const PlatformRouterCredentialStore(
        FlutterSecureStorage(),
      ),
    ),
  );
}
