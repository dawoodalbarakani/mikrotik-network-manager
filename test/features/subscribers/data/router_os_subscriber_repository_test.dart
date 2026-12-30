import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/data/router_os_api_client.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_credential_store.dart';
import 'package:mikrotik_network_manager/features/subscribers/data/router_os_subscriber_repository.dart';
import 'package:mikrotik_network_manager/features/subscribers/domain/entities/ppp_subscriber.dart';

void main() {
  test(
    'loads PPP secrets and joins active sessions without reading passwords',
    () async {
      final subscribers = await _withPeer(
        (peer) async {
          expect(await peer.readSentence(), [
            '/login',
            '=name=admin',
            '=password=secret',
          ]);
          await peer.send(['!done']);
          expect(await peer.readSentence(), [
            '/ppp/secret/print',
            '=.proplist=.id,name,service,profile,disabled,comment,caller-id,remote-address,local-address',
          ]);
          await peer.send([
            '!re',
            '=.id=*A',
            '=name=alice',
            '=service=pppoe',
            '=profile=home-20m',
            '=disabled=false',
            '=comment=Home account',
          ]);
          await peer.send([
            '!re',
            '=.id=*B',
            '=name=bob',
            '=service=pppoe',
            '=profile=default',
            '=disabled=true',
          ]);
          await peer.send(['!done']);
          expect(await peer.readSentence(), [
            '/ppp/active/print',
            '=.proplist=name,service,caller-id,address,uptime,session-id',
          ]);
          await peer.send([
            '!re',
            '=name=alice',
            '=service=pppoe',
            '=caller-id=AA:BB:CC:DD:EE:FF',
            '=address=10.10.0.2',
            '=uptime=1h20m',
            '=session-id=*1',
          ]);
          await peer.send(['!done']);
        },
        (port) => RouterOsSubscriberRepository(
          const RouterOsAutoApiClient(),
          _Credentials(),
        ).fetch(_router(port)),
      );

      expect(subscribers, hasLength(2));
      expect(subscribers.first.id, '*A');
      expect(subscribers.first.name, 'alice');
      expect(subscribers.first.isActive, isTrue);
      expect(subscribers.first.activeSessions.single.address, '10.10.0.2');
      expect(subscribers.first.profile, 'home-20m');
      expect(subscribers.last.isDisabled, isTrue);
      expect(subscribers.last.isActive, isFalse);
    },
  );

  test(
    'creates a PPP secret with its password in the API request only',
    () async {
      await _withPeer(
        (peer) async {
          await peer.readSentence();
          await peer.send(['!done']);
          expect(await peer.readSentence(), [
            '/ppp/secret/add',
            '=name=alice',
            '=service=pppoe',
            '=profile=home-20m',
            '=comment=Home account',
            '=caller-id=',
            '=remote-address=',
            '=local-address=',
            '=disabled=no',
            '=password=transient-password',
          ]);
          await peer.send(['!done']);
        },
        (port) =>
            RouterOsSubscriberRepository(
              const RouterOsAutoApiClient(),
              _Credentials(),
            ).create(
              _router(port),
              const PppSubscriberDraft(
                name: 'alice',
                service: 'pppoe',
                password: 'transient-password',
                profile: 'home-20m',
                comment: 'Home account',
              ),
            ),
      );
    },
  );
  ;

  test(
    'updates a PPP secret by internal ID and omits an unchanged password',
    () async {
      await _withPeer(
        (peer) async {
          await peer.readSentence();
          await peer.send(['!done']);
          expect(await peer.readSentence(), [
            '/ppp/secret/set',
            '=.id=*A',
            '=name=alice',
            '=service=pppoe',
            '=profile=business',
            '=comment=',
            '=caller-id=',
            '=remote-address=',
            '=local-address=',
            '=disabled=no',
          ]);
          await peer.send(['!done']);
        },
        (port) =>
            RouterOsSubscriberRepository(
              const RouterOsAutoApiClient(),
              _Credentials(),
            ).update(
              _router(port),
              '*A',
              const PppSubscriberDraft(
                name: 'alice',
                service: 'pppoe',
                profile: 'business',
              ),
            ),
      );
    },
  );
  ;

  test('enables a PPP secret using its internal ID', () async {
    await _withPeer(
      (peer) async {
        await peer.readSentence();
        await peer.send(['!done']);
        expect(await peer.readSentence(), [
          '/ppp/secret/set',
          '=.id=*A',
          '=disabled=no',
        ]);
        await peer.send(['!done']);
      },
      (port) => RouterOsSubscriberRepository(
        const RouterOsAutoApiClient(),
        _Credentials(),
      ).setDisabled(_router(port), '*A', false),
    );
  });

  test('removes a PPP secret using its internal ID', () async {
    await _withPeer(
      (peer) async {
        await peer.readSentence();
        await peer.send(['!done']);
        expect(await peer.readSentence(), ['/ppp/secret/remove', '=.id=*A']);
        await peer.send(['!done']);
      },
      (port) => RouterOsSubscriberRepository(
        const RouterOsAutoApiClient(),
        _Credentials(),
      ).delete(_router(port), '*A'),
    );
  });

  test(
    'fails before connecting if saved router credentials are absent',
    () async {
      final repository = RouterOsSubscriberRepository(
        const RouterOsAutoApiClient(),
        _Credentials(missing: true),
      );
      await expectLater(
        repository.fetch(_router(8728)),
        throwsA(isA<StateError>()),
      );
    },
  );
}

RouterProfile _router(int port) => RouterProfile(
  id: 7,
  name: 'Test',
  address: '127.0.0.1',
  apiPort: port,
  username: 'admin',
);

class _Credentials implements RouterCredentialStore {
  _Credentials({this.missing = false});
  final bool missing;
  @override
  Future<String?> readPassword({required int routerId}) async =>
      missing ? null : 'secret';
  @override
  Future<void> writePassword({
    required int routerId,
    required String password,
  }) async {}
  @override
  Future<void> deletePassword({required int routerId}) async {}
}

Future<T> _withPeer<T>(
  Future<void> Function(_Peer) serve,
  Future<T> Function(int) run,
) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final task = server.first.then((socket) async {
    try {
      await serve(_Peer(socket));
    } finally {
      socket.destroy();
    }
  });
  try {
    final result = await run(server.port);
    await task.timeout(const Duration(seconds: 5));
    return result;
  } finally {
    await server.close();
  }
}

class _Peer {
  _Peer(this.socket)
    : input = StreamIterator<int>(socket.expand((chunk) => chunk));
  final Socket socket;
  final StreamIterator<int> input;
  Future<int> byte() async {
    if (!await input.moveNext().timeout(const Duration(seconds: 5))) {
      throw StateError('closed');
    }
    return input.current;
  }

  Future<int> length() async {
    final b = await byte();
    if (b < 128) return b;
    if (b < 192) return ((b & 63) << 8) | await byte();
    if (b < 224) return ((b & 31) << 16) | ((await byte()) << 8) | await byte();
    if (b < 240) {
      return ((b & 15) << 24) |
          ((await byte()) << 16) |
          ((await byte()) << 8) |
          await byte();
    }
    return (await byte() << 24) |
        (await byte() << 16) |
        (await byte() << 8) |
        await byte();
  }

  Future<List<String>> readSentence() async {
    final words = <String>[];
    while (true) {
      final n = await length();
      if (n == 0) return words;
      final data = <int>[];
      for (var i = 0; i < n; i++) {
        data.add(await byte());
      }
      words.add(utf8.decode(data));
    }
  }

  Future<void> send(List<String> words) async {
    final data = <int>[];
    for (final word in words) {
      final bytes = utf8.encode(word);
      data
        ..add(bytes.length)
        ..addAll(bytes);
    }
    socket.add([...data, 0]);
    await socket.flush();
  }
}
