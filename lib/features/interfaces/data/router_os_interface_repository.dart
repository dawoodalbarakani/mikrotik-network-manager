import '../../routers/data/router_os_api_client.dart';
import '../../routers/domain/entities/router_profile.dart';
import '../../routers/domain/repositories/router_credential_store.dart';
import '../domain/entities/network_interface.dart';
import '../domain/repositories/network_interface_repository.dart';

class RouterOsInterfaceRepository implements NetworkInterfaceRepository {
  const RouterOsInterfaceRepository(this._client, this._credentialStore);

  final RouterOsApiClient _client;
  final RouterCredentialStore _credentialStore;

  @override
  Future<List<NetworkInterface>> fetch(RouterProfile router) async {
    final id = router.id;
    if (id == null) {
      throw StateError('The router must be saved before reading interfaces.');
    }
    final password = await _credentialStore.readPassword(routerId: id);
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
      final result = await session.execute(
        '/interface/print',
        arguments: const {
          '.proplist': 'name,type,disabled,running,mtu,mac-address,comment',
        },
      );
      final interfaces = <NetworkInterface>[];
      for (final record in result.records) {
        final name = record['name'];
        if (name == null || name.isEmpty) continue;
        Map<String, String>? traffic;
        try {
          final trafficResult = await session.execute(
            '/interface/monitor-traffic',
            arguments: {'interface': name, 'once': ''},
          );
          traffic = trafficResult.records
              .where((item) => item['name'] == null || item['name'] == name)
              .firstOrNull;
        } on RouterOsException {
          // Keep the interface visible when its driver does not expose counters.
          // Missing traffic remains null in the domain model and UI.
        }
        interfaces.add(
          NetworkInterface.fromApiRecords(interface: record, traffic: traffic),
        );
      }
      return List.unmodifiable(interfaces);
    } finally {
      await session.close();
    }
  }
}
