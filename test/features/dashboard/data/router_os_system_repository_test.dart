import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/dashboard/data/router_os_system_repository.dart';
import 'package:mikrotik_network_manager/features/routers/data/router_os_api_client.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_credential_store.dart';

void main() {
  group('RouterOsSystemRepository', () {
    test(
      'reads identity and live resource metrics using secure credentials',
      () async {
        final metrics = await _withRouter(
          (peer) async {
            expect(await peer.readSentence(), [
              '/login',
              '=name=admin',
              '=password=secure-secret',
            ]);
            await peer.sendSentence(['!done']);
            expect(await peer.readSentence(), [
              '/system/identity/print',
              '=.proplist=name',
            ]);
            await peer.sendSentence(['!re', '=name=Edge Router']);
            await peer.sendSentence(['!done']);
            expect(await peer.readSentence(), [
              '/system/resource/print',
              '=.proplist=version,uptime,cpu-load,free-memory,total-memory,board-name,platform,cpu-count,cpu-frequency',
            ]);
            await peer.sendSentence([
              '!re',
              '=version=7.18.2',
              '=uptime=2d04:00:00',
              '=cpu-load=19',
              '=free-memory=805306368',
              '=total-memory=1073741824',
              '=board-name=RB5009UG+S+',
              '=platform=MikroTik',
              '=cpu-count=4',
              '=cpu-frequency=1400',
            ]);
            await peer.sendSentence(['!done']);
          },
          (port) async {
            final repository = RouterOsSystemRepository(
              const RouterOsAutoApiClient(),
              _Credentials('secure-secret'),
            );
            return repository.fetch(
              RouterProfile(
                id: 42,
                name: 'Edge',
                address: InternetAddress.loopbackIPv4.address,
                apiPort: port,
                username: 'admin',
              ),
            );
          },
        );

        expect(metrics.identity, 'Edge Router');
        expect(metrics.cpuLoadPercent, 19);
        expect(metrics.memoryUsage, closeTo(0.25, 0.0001));
        expect(metrics.boardName, 'RB5009UG+S+');
        expect(metrics.cpuCount, 4);
        expect(metrics.cpuFrequencyMhz, 1400);
      },
    );

    test(
      'does not open a network connection when secure credentials are absent',
      () async {
        final repository = RouterOsSystemRepository(
          const RouterOsAutoApiClient(),
          _Credentials(null),
        );

        await expectLater(
          repository.fetch(
            const RouterProfile(
              id: 42,
              name: 'Edge',
              address: '127.0.0.1',
              apiPort: 8728,
              username: 'admin',
            ),
          ),
          throwsA(isA<StateError>()),
        );
      },
    );
  });
}

class _Credentials implements RouterCredentialStore {
  const _Credentials(this.password);
  final String? password;
  @override
  Future<String?> readPassword({required int routerId}) async => password;
  @override
  Future<void> writePassword({
    required int routerId,
    required String password,
  }) async {}
  @override
  Future<void> deletePassword({required int routerId}) async {}
}

Future<T> _withRouter<T>(
  Future<void> Function(_Peer peer) serve,
  Future<T> Function(int port) connect,
) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final accepted = server.first;
  final task = accepted.then((socket) async {
    try {
      await serve(_Peer(socket));
    } finally {
      socket.destroy();
    }
  });
  try {
    final result = await connect(server.port);
    await task.timeout(const Duration(seconds: 3));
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

  Future<int> _readByte() async {
    if (!await input.moveNext().timeout(const Duration(seconds: 3))) {
      throw StateError('Socket closed before the test completed.');
    }
    return input.current;
  }

  Future<int> _readLength() async {
    final first = await _readByte();
    if ((first & 0x80) == 0) return first;
    if ((first & 0xc0) == 0x80) {
      return ((first & 0x3f) << 8) | await _readByte();
    }
    if ((first & 0xe0) == 0xc0) {
      return ((first & 0x1f) << 16) |
          ((await _readByte()) << 8) |
          await _readByte();
    }
    if ((first & 0xf0) == 0xe0) {
      return ((first & 0x0f) << 24) |
          ((await _readByte()) << 16) |
          ((await _readByte()) << 8) |
          await _readByte();
    }
    return ((await _readByte()) << 24) |
        ((await _readByte()) << 16) |
        ((await _readByte()) << 8) |
        await _readByte();
  }

  Future<List<String>> readSentence() async {
    final words = <String>[];
    while (true) {
      final length = await _readLength();
      if (length == 0) return words;
      final bytes = <int>[];
      for (var i = 0; i < length; i++) {
        bytes.add(await _readByte());
      }
      words.add(utf8.decode(bytes));
    }
  }

  Future<void> sendSentence(List<String> words) async {
    final bytes = <int>[];
    for (final word in words) {
      final encoded = utf8.encode(word);
      if (encoded.length >= 0x80) throw StateError('Test word too long.');
      bytes
        ..add(encoded.length)
        ..addAll(encoded);
    }
    socket.add([...bytes, 0]);
    await socket.flush();
  }
}
