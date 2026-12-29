import '../entities/router_profile.dart';

abstract interface class RouterConnectionTester {
  Future<RouterConnectionInfo> test(RouterProfile router, String password);
}

class RouterConnectionInfo {
  const RouterConnectionInfo({
    required this.identity,
    required this.version,
    required this.uptime,
  });

  final String identity;
  final String version;
  final String uptime;
}
