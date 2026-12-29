import '../domain/entities/router_profile.dart';
import '../domain/repositories/router_connection_tester.dart';
import 'router_os_api_client.dart';

class RouterOsConnectionTester implements RouterConnectionTester {
  const RouterOsConnectionTester(this._client);
  final RouterOsV6ApiClient _client;

  @override
  Future<RouterConnectionInfo> test(
    RouterProfile router,
    String password,
  ) async {
    final result = await _client.testConnection(
      host: router.address,
      port: router.apiPort,
      username: router.username,
      password: password,
      useTls: router.useTls,
    );
    return RouterConnectionInfo(
      identity: result.identity,
      version: result.version,
      uptime: result.uptime,
    );
  }
}
