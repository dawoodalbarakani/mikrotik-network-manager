import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/data/router_os_api_client.dart';

void main() {
  final v6Username = Platform.environment['ROUTEROS_V6_USERNAME'];
  final v6Password = Platform.environment['ROUTEROS_V6_PASSWORD'];
  final v7Username = Platform.environment['ROUTEROS_V7_USERNAME'];
  final v7Password = Platform.environment['ROUTEROS_V7_PASSWORD'];
  final v6Port = int.tryParse(
    Platform.environment['ROUTEROS_V6_PORT'] ?? '',
  );
  final v7Port = int.tryParse(
    Platform.environment['ROUTEROS_V7_PORT'] ?? '',
  );

  test(
    'connects to the live RouterOS v6 test router',
    () async {
      final info = await const RouterOsV6ApiClient().testConnection(
        host: Platform.environment['ROUTEROS_V6_HOST'] ?? 'v6.momken.com',
        port: v6Port!,
        username: v6Username!,
        password: v6Password!,
        useTls: Platform.environment['ROUTEROS_V6_TLS'] == 'true',
      );
      expect(info.version.split('.').first, '6');
      expect(info.identity, isNotEmpty);
    },
    skip: v6Username == null ||
        v6Username.isEmpty ||
        v6Password == null ||
        v6Password.isEmpty ||
        v6Port == null,
  );

  test(
    'connects to the live RouterOS v7 test router',
    () async {
      final info = await const RouterOsV7ApiClient().testConnection(
        host: Platform.environment['ROUTEROS_V7_HOST'] ?? 'v7.momken.com',
        port: v7Port!,
        username: v7Username!,
        password: v7Password!,
        useTls: Platform.environment['ROUTEROS_V7_TLS'] == 'true',
      );
      expect(info.version.split('.').first, '7');
      expect(info.identity, isNotEmpty);
    },
    skip: v7Username == null ||
        v7Username.isEmpty ||
        v7Password == null ||
        v7Password.isEmpty ||
        v7Port == null,
  );
}
