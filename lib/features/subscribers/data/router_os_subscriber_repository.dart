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
    final session = await _connect(router);
    try {
      final secrets = await session.execute(
        '/ppp/secret/print',
        arguments: const {
          '.proplist':
              '.id,name,service,profile,disabled,comment,caller-id,remote-address,local-address',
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
            id: record['.id'],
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

  @override
  Future<void> create(RouterProfile router, PppSubscriberDraft draft) async {
    _validateDraft(draft, requirePassword: true);
    final session = await _connect(router);
    try {
      await session.execute(
        '/ppp/secret/add',
        arguments: _draftArguments(draft, includePassword: true),
      );
    } finally {
      await session.close();
    }
  }

  @override
  Future<void> update(
    RouterProfile router,
    String id,
    PppSubscriberDraft draft,
  ) async {
    _validateId(id);
    _validateDraft(draft, requirePassword: false);
    final session = await _connect(router);
    try {
      await session.execute(
        '/ppp/secret/set',
        arguments: {
          '.id': id,
          ..._draftArguments(
            draft,
            includePassword: draft.password?.isNotEmpty == true,
          ),
        },
      );
    } finally {
      await session.close();
    }
  }

  @override
  Future<void> setDisabled(
    RouterProfile router,
    String id,
    bool disabled,
  ) async {
    _validateId(id);
    final session = await _connect(router);
    try {
      await session.execute(
        '/ppp/secret/set',
        arguments: {'.id': id, 'disabled': disabled ? 'yes' : 'no'},
      );
    } finally {
      await session.close();
    }
  }

  @override
  Future<void> delete(RouterProfile router, String id) async {
    _validateId(id);
    final session = await _connect(router);
    try {
      await session.execute('/ppp/secret/remove', arguments: {'.id': id});
    } finally {
      await session.close();
    }
  }

  Future<RouterOsV6Session> _connect(RouterProfile router) async {
    final routerId = router.id;
    if (routerId == null) {
      throw StateError('The router must be saved before managing subscribers.');
    }
    final password = await _credentialStore.readPassword(routerId: routerId);
    if (password == null) {
      throw StateError('Router credentials are missing from secure storage.');
    }
    return _client.connect(
      host: router.address,
      port: router.apiPort,
      username: router.username,
      password: password,
      useTls: router.useTls,
    );
  }

  Map<String, String> _draftArguments(
    PppSubscriberDraft draft, {
    required bool includePassword,
  }) => {
    'name': draft.name.trim(),
    'service': draft.service,
    'profile': draft.profile?.trim() ?? '',
    'comment': draft.comment?.trim() ?? '',
    'caller-id': draft.callerId?.trim() ?? '',
    'remote-address': draft.remoteAddress?.trim() ?? '',
    'local-address': draft.localAddress?.trim() ?? '',
    'disabled': draft.isDisabled ? 'yes' : 'no',
    if (includePassword) 'password': draft.password!,
  };

  void _validateDraft(
    PppSubscriberDraft draft, {
    required bool requirePassword,
  }) {
    if (draft.name.trim().isEmpty) {
      throw const RouterOsException('A PPP username is required.');
    }
    const services = {'any', 'async', 'pppoe', 'pptp', 'l2tp', 'ovpn', 'sstp'};
    if (!services.contains(draft.service)) {
      throw const RouterOsException('The selected PPP service is invalid.');
    }
    if (requirePassword &&
        (draft.password == null || draft.password!.isEmpty)) {
      throw const RouterOsException('A PPP password is required.');
    }
  }

  void _validateId(String id) {
    if (id.trim().isEmpty) {
      throw const RouterOsException('A valid RouterOS secret ID is required.');
    }
  }
}
