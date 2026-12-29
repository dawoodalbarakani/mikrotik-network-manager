import '../../routers/data/router_os_api_client.dart';
import '../../routers/domain/entities/router_profile.dart';
import '../../routers/domain/repositories/router_credential_store.dart';
import '../domain/entities/ppp_subscriber.dart';
import '../domain/repositories/subscriber_repository.dart';

class RouterOsSubscriberRepository implements SubscriberRepository {
  const RouterOsSubscriberRepository(this._client, this._credentialStore);

  final RouterOsApiClient _client;
  final RouterCredentialStore _credentialStore;

  @override
  Future<List<PppSubscriber>> fetch(RouterProfile router) async {
    final routerId = router.id;
    if (routerId == null) {
      throw StateError('The router must be saved before reading subscribers.');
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
      final secrets = await session.execute(
        '/ppp/secret/print',
        arguments: const {
          '.proplist':
              'name,service,profile,disabled,comment,caller-id,remote-address,local-address',
        },
      );
      final active = await session.execute(
        '/ppp/active/print',
        arguments: const {
          '.proplist': 'name,service,caller-id,address,uptime,session-id',
        },
      );
      final sessionsByName = <String, List<PppActiveSession>>{};
      for (final record in active.records) {
        final name = record['name'];
        if (name == null || name.isEmpty) continue;
        sessionsByName
            .putIfAbsent(name, () => [])
            .add(
              PppActiveSession(
                service: record['service'] ?? 'unknown',
                callerId: record['caller-id'],
                address: record['address'],
                uptime: record['uptime'],
                sessionId: record['session-id'],
              ),
            );
      }
      final subscribers = <PppSubscriber>[];
      for (final record in secrets.records) {
        final name = record['name'];
        if (name == null || name.isEmpty) continue;
        subscribers.add(
          PppSubscriber(
            name: name,
            service: record['service'] ?? 'any',
            profile: record['profile'],
            isDisabled: record['disabled'] == 'true',
            comment: record['comment'],
            callerId: record['caller-id'],
            remoteAddress: record['remote-address'],
            localAddress: record['local-address'],
            activeSessions: List.unmodifiable(sessionsByName[name] ?? const []),
          ),
        );
      }
      return List.unmodifiable(subscribers);
    } finally {
      await session.close();
    }
  }
}
