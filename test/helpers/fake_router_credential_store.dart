import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_credential_store.dart';

class FakeRouterCredentialStore implements RouterCredentialStore {
  final Map<int, String> passwords = {};
  bool failWrites = false;

  @override
  Future<void> writePassword({
    required int routerId,
    required String password,
  }) async {
    if (failWrites) throw StateError('Secure storage is unavailable.');
    passwords[routerId] = password;
  }

  @override
  Future<String?> readPassword({required int routerId}) async {
    return passwords[routerId];
  }

  @override
  Future<void> deletePassword({required int routerId}) async {
    passwords.remove(routerId);
  }
}
