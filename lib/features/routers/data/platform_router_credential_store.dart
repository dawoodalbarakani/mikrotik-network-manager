import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/repositories/router_credential_store.dart';

class PlatformRouterCredentialStore implements RouterCredentialStore {
  const PlatformRouterCredentialStore(this._storage);

  final FlutterSecureStorage _storage;

  String _passwordKey(int routerId) => 'router.$routerId.password';

  @override
  Future<void> writePassword({
    required int routerId,
    required String password,
  }) {
    return _storage.write(key: _passwordKey(routerId), value: password);
  }

  @override
  Future<String?> readPassword({required int routerId}) {
    return _storage.read(key: _passwordKey(routerId));
  }

  @override
  Future<void> deletePassword({required int routerId}) {
    return _storage.delete(key: _passwordKey(routerId));
  }
}
