import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/data/router_os_api_client.dart';

void main() {
  group('RouterOS v6 API client', () {
    test(
      'uses plaintext login for RouterOS 6.43 and reads live system data',
      () async {
        final result = await _withRouter(
          (peer) async {
            final login = await peer.readSentence();
            expect(login, ['/login', '=name=admin', '=password=secret']);
            await peer.sendSentence(['!done']);

            final identity = await peer.readSentence();
            expect(identity, ['/system/identity/print', '=.proplist=name']);
            await peer.sendSentence(['!re', '=name=Branch Router']);
            await peer.sendSentence(['!done']);

            final resource = await peer.readSentence();
            expect(resource, [
              '/system/resource/print',
              '=.proplist=version,uptime',
            ]);
            await peer.sendSentence([
              '!re',
              '=version=6.49.10 (stable)',
              '=uptime=3d04:12:08',
            ]);
            await peer.sendSentence(['!done']);
          },
          (port) => const RouterOsV6ApiClient().testConnection(
            host: InternetAddress.loopbackIPv4.address,
            port: port,
            username: 'admin',
            password: 'secret',
            useTls: false,
          ),
        );

        expect(result.identity, 'Branch Router');
        expect(result.version, '6.49.10 (stable)');
        expect(result.uptime, '3d04:12:08');
      },
    );

    test(
      'falls back to MD5 challenge response on RouterOS before 6.43',
      () async {
        final result = await _withRouter(
          (peer) async {
            final initialLogin = await peer.readSentence();
            expect(initialLogin, ['/login', '=name=admin', '=password=secret']);
            await peer.sendSentence([
              '!done',
              '=ret=0123456789abcdef0123456789abcdef',
            ]);

            final challengeResponse = await peer.readSentence();
            expect(challengeResponse, [
              '/login',
              '=name=admin',
              '=response=00ebbe7c3df6b3d902bfd1f355c6e63289',
            ]);
            await peer.sendSentence(['!done']);

            expect(await peer.readSentence(), [
              '/system/identity/print',
              '=.proplist=name',
            ]);
            await peer.sendSentence(['!re', '=name=Legacy Router']);
            await peer.sendSentence(['!done']);

            expect(await peer.readSentence(), [
              '/system/resource/print',
              '=.proplist=version,uptime',
            ]);
            await peer.sendSentence([
              '!re',
              '=version=6.42.12 (long-term)',
              '=uptime=12h30m',
            ]);
            await peer.sendSentence(['!done']);
          },
          (port) => const RouterOsV6ApiClient().testConnection(
            host: InternetAddress.loopbackIPv4.address,
            port: port,
            username: 'admin',
            password: 'secret',
            useTls: false,
          ),
        );

        expect(result.identity, 'Legacy Router');
        expect(result.version, '6.42.12 (long-term)');
        expect(result.uptime, '12h30m');
      },
    );

    test(
      'executes arbitrary v6 API commands and returns every result row',
      () async {
        final rows = await _withRouter(
          (peer) async {
            await peer.readSentence();
            await peer.sendSentence(['!done']);
            expect(await peer.readSentence(), [
              '/ip/address/print',
              '=.proplist=address,interface',
              '?interface=ether1',
            ]);
            await peer.sendSentence([
              '!re',
              '=address=192.168.88.1/24',
              '=interface=ether1',
            ]);
            await peer.sendSentence([
              '!re',
              '=address=192.168.89.1/24',
              '=interface=ether1',
            ]);
            await peer.sendSentence(['!done', '=ret=*3']);
          },
          (port) async {
            final session = await const RouterOsV6ApiClient().connect(
              host: InternetAddress.loopbackIPv4.address,
              port: port,
              username: 'admin',
              password: 'secret',
              useTls: false,
            );
            try {
              return await session.execute(
                '/ip/address/print',
                arguments: const {'.proplist': 'address,interface'},
                queries: const ['?interface=ether1'],
              );
            } finally {
              await session.close();
            }
          },
        );

        expect(rows.records, [
          {'!re': '!re', 'address': '192.168.88.1/24', 'interface': 'ether1'},
          {'!re': '!re', 'address': '192.168.89.1/24', 'interface': 'ether1'},
        ]);
        expect(rows.done, {'!done': '!done', 'ret': '*3'});
      },
    );

    test(
      'surfaces RouterOS authentication traps without issuing commands',
      () async {
        await expectLater(
          _withRouter(
            (peer) async {
              expect(await peer.readSentence(), [
                '/login',
                '=name=admin',
                '=password=wrong',
              ]);
              await peer.sendSentence([
                '!trap',
                '=message=invalid user name or password (6)',
              ]);
              await peer.sendSentence(['!done']);
            },
            (port) => const RouterOsV6ApiClient().testConnection(
              host: InternetAddress.loopbackIPv4.address,
              port: port,
              username: 'admin',
              password: 'wrong',
              useTls: false,
            ),
          ),
          throwsA(
            isA<RouterOsException>().having(
              (error) => error.message,
              'message',
              contains('invalid user name or password'),
            ),
          ),
        );
      },
    );

    test('converts command traps into API errors', () async {
      await expectLater(
        _withRouter(
          (peer) async {
            await peer.readSentence();
            await peer.sendSentence(['!done']);
            expect(await peer.readSentence(), ['/system/clock/print']);
            await peer.sendSentence([
              '!trap',
              '=category=0',
              '=message=no such command or directory',
            ]);
            await peer.sendSentence(['!done']);
          },
          (port) async {
            final session = await const RouterOsV6ApiClient().connect(
              host: InternetAddress.loopbackIPv4.address,
              port: port,
              username: 'admin',
              password: 'secret',
              useTls: false,
            );
            try {
              await session.execute('/system/clock/print');
            } finally {
              await session.close();
            }
          },
        ),
        throwsA(
          isA<RouterOsException>().having(
            (error) => error.message,
            'message',
            contains('no such command'),
          ),
        ),
      );
    });

    test(
      'RouterOS v7 client authenticates and reads real system fields',
      () async {
        final result = await _withRouter(
          (peer) async {
            expect(await peer.readSentence(), [
              '/login',
              '=name=admin',
              '=password=secret',
            ]);
            await peer.sendSentence(['!done']);
            expect(await peer.readSentence(), [
              '/system/identity/print',
              '=.proplist=name',
            ]);
            await peer.sendSentence(['!re', '=name=Core Router']);
            await peer.sendSentence(['!done']);
            expect(await peer.readSentence(), [
              '/system/resource/print',
              '=.proplist=version,uptime',
            ]);
            await peer.sendSentence([
              '!re',
              '=version=7.18.2 (stable)',
              '=uptime=5d02:10:00',
            ]);
            await peer.sendSentence(['!done']);
          },
          (port) => const RouterOsV7ApiClient().testConnection(
            host: InternetAddress.loopbackIPv4.address,
            port: port,
            username: 'admin',
            password: 'secret',
            useTls: false,
          ),
        );

        expect(result.identity, 'Core Router');
        expect(result.version, '7.18.2 (stable)');
        expect(result.uptime, '5d02:10:00');
      },
    );

    test(
      'version-aware client accepts RouterOS v7 without a second login',
      () async {
        final result = await _withRouter(
          (peer) async {
            await peer.readSentence();
            await peer.sendSentence(['!done']);
            await peer.readSentence();
            await peer.sendSentence(['!re', '=name=Auto Detected Router']);
            await peer.sendSentence(['!done']);
            await peer.readSentence();
            await peer.sendSentence(['!re', '=version=7.17.1', '=uptime=2d']);
            await peer.sendSentence(['!done']);
          },
          (port) => const RouterOsAutoApiClient().testConnection(
            host: InternetAddress.loopbackIPv4.address,
            port: port,
            username: 'admin',
            password: 'secret',
            useTls: false,
          ),
        );

        expect(result.version, '7.17.1');
      },
    );

    test(
      'recognizes RouterOS 7.18+ !empty and consumes the following !done',
      () async {
        final result = await _withRouter(
          (peer) async {
            await peer.readSentence();
            await peer.sendSentence(['!done']);
            expect(await peer.readSentence(), ['/ip/arp/print']);
            await peer.sendSentence(['!empty']);
            await peer.sendSentence(['!done']);
          },
          (port) async {
            final session = await const RouterOsV7ApiClient().connect(
              host: InternetAddress.loopbackIPv4.address,
              port: port,
              username: 'admin',
              password: 'secret',
              useTls: false,
            );
            try {
              return await session.execute('/ip/arp/print');
            } finally {
              await session.close();
            }
          },
        );

        expect(result.isEmpty, isTrue);
        expect(result.records, isEmpty);
        expect(result.done, {'!done': '!done'});
      },
    );

    test('does not report RouterOS v7 as verified by the v6 client', () async {
      await expectLater(
        _withRouter(
          (peer) async {
            await peer.readSentence();
            await peer.sendSentence(['!done']);
            await peer.readSentence();
            await peer.sendSentence(['!re', '=name=Router v7']);
            await peer.sendSentence(['!done']);
            await peer.readSentence();
            await peer.sendSentence(['!re', '=version=7.16.2', '=uptime=1d']);
            await peer.sendSentence(['!done']);
          },
          (port) => const RouterOsV6ApiClient().testConnection(
            host: InternetAddress.loopbackIPv4.address,
            port: port,
            username: 'admin',
            password: 'secret',
            useTls: false,
          ),
        ),
        throwsA(
          isA<RouterOsException>().having(
            (error) => error.message,
            'message',
            contains('v6 only'),
          ),
        ),
      );
    });

    test(
      'rejects oversized RouterOS words before allocating their body',
      () async {
        await expectLater(
          _withRouter(
            (peer) async {
              await peer.readSentence();
              await peer.sendRaw([0xe1, 0, 0, 1]);
            },
            (port) => const RouterOsV6ApiClient().connect(
              host: InternetAddress.loopbackIPv4.address,
              port: port,
              username: 'admin',
              password: 'secret',
              useTls: false,
            ),
          ),
          throwsA(
            isA<RouterOsException>().having(
              (error) => error.message,
              'message',
              contains('word exceeds the safety limit'),
            ),
          ),
        );
      },
    );

    test('rejects incomplete identity and resource replies', () async {
      await expectLater(
        _withRouter(
          (peer) async {
            await peer.readSentence();
            await peer.sendSentence(['!done']);
            await peer.readSentence();
            await peer.sendSentence(['!done']);
          },
          (port) => const RouterOsV6ApiClient().testConnection(
            host: InternetAddress.loopbackIPv4.address,
            port: port,
            username: 'admin',
            password: 'secret',
            useTls: false,
          ),
        ),
        throwsA(isA<RouterOsException>()),
      );
    });
  });

  test('encodes RouterOS variable-length word boundaries', () {
    expect(RouterOsProtocol.encodeWord(''), [0]);
    expect(RouterOsProtocol.encodeWord('abc'), [3, 97, 98, 99]);
    expect(RouterOsProtocol.encodeWord('a'.padRight(128, 'a')).take(2), [
      0x80,
      0x80,
    ]);
    expect(RouterOsProtocol.encodeWord('a'.padRight(0x4000, 'a')).take(3), [
      0xc0,
      0x40,
      0,
    ]);
    expect(RouterOsProtocol.encodeWord('a'.padRight(0x200000, 'a')).take(4), [
      0xe0,
      0x20,
      0,
      0,
    ]);
  });
}

Future<T> _withRouter<T>(
  Future<void> Function(_RouterPeer peer) serve,
  Future<T> Function(int port) connect,
) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final accepted = server.first;
  final serverTask = accepted.then((socket) async {
    try {
      await serve(_RouterPeer(socket));
    } finally {
      socket.destroy();
    }
  });
  try {
    final result = await connect(server.port);
    await serverTask.timeout(const Duration(seconds: 2));
    return result;
  } finally {
    await server.close();
  }
}

List<int> _word(String word) {
  final bytes = utf8.encode(word);
  if (bytes.length >= 0x80) throw StateError('Test fixture word is too long.');
  return [bytes.length, ...bytes];
}

class _RouterPeer {
  _RouterPeer(this.socket)
    : _input = StreamIterator<int>(socket.expand((c) => c));

  final Socket socket;
  final StreamIterator<int> _input;

  Future<int> _byte() async {
    if (!await _input.moveNext().timeout(const Duration(seconds: 2))) {
      throw StateError('Client closed the socket before the test completed.');
    }
    return _input.current;
  }

  Future<List<String>> readSentence() async {
    final words = <String>[];
    while (true) {
      final length = await readLength();
      if (length == 0) return words;
      words.add(utf8.decode(await readBytes(length)));
    }
  }

  Future<void> sendSentence(List<String> words) async {
    socket.add([for (final word in words) ..._word(word), 0]);
    await socket.flush();
  }

  Future<void> sendRaw(List<int> bytes) async {
    socket.add(bytes);
    await socket.flush();
  }

  Future<int> readLength() async {
    final first = await _byte();
    if ((first & 0x80) == 0) return first;
    if ((first & 0xc0) == 0x80) return ((first & 0x3f) << 8) | await _byte();
    if ((first & 0xe0) == 0xc0) {
      return ((first & 0x1f) << 16) | ((await _byte()) << 8) | await _byte();
    }
    if ((first & 0xf0) == 0xe0) {
      return ((first & 0x0f) << 24) |
          ((await _byte()) << 16) |
          ((await _byte()) << 8) |
          await _byte();
    }
    if (first == 0xf0) {
      return ((await _byte()) << 24) |
          ((await _byte()) << 16) |
          ((await _byte()) << 8) |
          await _byte();
    }
    throw StateError('Invalid test-client length prefix.');
  }

  Future<List<int>> readBytes(int length) async {
    final result = <int>[];
    for (var i = 0; i < length; i++) {
      result.add(await _byte());
    }
    return result;
  }
}
