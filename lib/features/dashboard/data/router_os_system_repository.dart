import '../../routers/data/router_os_api_client.dart';
import '../../routers/domain/entities/router_profile.dart';
import '../../routers/domain/repositories/router_credential_store.dart';
import '../domain/entities/router_system_metrics.dart';
import '../domain/repositories/router_system_repository.dart';

class RouterOsSystemRepository implements RouterSystemRepository {
  const RouterOsSystemRepository(this._client, this._credentialStore);

  final RouterOsApiClient _client;
  final RouterCredentialStore _credentialStore;

  @override
  Future<RouterSystemMetrics> fetch(RouterProfile router) async {
    final routerId = router.id;
    if (routerId == null) {
      throw StateError('The router must be saved before reading live metrics.');
    }
    final password = await _credentialStore.readPassword(routerId: routerId);
    if (password == null) {
      throw StateError('Router credentials are missing from secure storage.');
    }

    final session = await _client.connect(
      host: router.address,
      port: router.apiPort,
      username: router.username,
      password: password,
      useTls: router.useTls,
    );
    try {
      final identityResult = await session.execute(
        '/system/identity/print',
        arguments: const {'.proplist': 'name'},
      );
      final resourceResult = await session.execute(
        '/system/resource/print',
        arguments: const {
          '.proplist':
              'version,uptime,cpu-load,free-memory,total-memory,board-name,platform,cpu-count,cpu-frequency',
        },
      );
      final identityRecords = identityResult.records;
      final resourceRecords = resourceResult.records;
      final identity = identityRecords.isEmpty
          ? null
          : identityRecords.first['name'];
      final resource = resourceRecords.isEmpty ? null : resourceRecords.first;
      if (identity == null || resource == null) {
        throw const RouterOsException(
          'RouterOS returned no system information records.',
        );
      }
      return RouterSystemMetrics.fromApiRecord(
        identity: identity,
        resource: resource,
      );
    } finally {
      await session.close();
    }
  }
}
