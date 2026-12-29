import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/data/router_os_api_client.dart';

void main() {
  group('RouterOsProtocol', () {
    test('encodes the RouterOS variable-length boundaries', () {
      expect(RouterOsProtocol.encodeWord(''), [0]);
      expect(RouterOsProtocol.encodeWord('abc'), [3, 97, 98, 99]);
      expect(RouterOsProtocol.encodeWord('a' * 128).take(2), [0x80, 0x80]);
      expect(RouterOsProtocol.encodeWord('a' * 0x4000).take(3), [
        0xc0,
        0x40,
        0,
      ]);
      expect(RouterOsProtocol.encodeWord('a' * 0x200000).take(4), [
        0xe0,
        0x20,
        0,
        0,
      ]);
    });
  });

  test(
    'authenticates and reads identity and resource from a TCP router',
    () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final receivedCommands = <String>[];
      final serverDone = Completer<void>();
      server.listen((socket) async {
        try {
          final input = StreamIterator<int>(socket.expand((chunk) => chunk));
          while (true) {
            final words = await _readSentence(input);
            if (words.isEmpty) continue;
            receivedCommands.add(words.first);
            if (words.first == '/login') {
              socket.add(_sentence(['!done']));
            } else if (words.first == '/system/identity/print') {
              socket.add(_sentence(['!re', '=name=Lab Router']));
              socket.add(_sentence(['!done']));
            } else if (words.first == '/system/resource/print') {
              socket.add(_sentence(['!re', '=version=7.16.2', '=uptime=1d2h']));
              socket.add(_sentence(['!done']));
            }
          }
        } catch (_) {
          serverDone.complete();
        }
      });

      try {
        final result = await const RouterOsApiClient().testConnection(
          host: InternetAddress.loopbackIPv4.address,
          port: server.port,
          username: 'admin',
          password: 'secret',
          useTls: false,
        );
        expect(result.identity, 'Lab Router');
        expect(result.version, '7.16.2');
        expect(result.uptime, '1d2h');
        expect(receivedCommands, [
          '/login',
          '/system/identity/print',
          '/system/resource/print',
        ]);
      } finally {
        await server.close();
        await serverDone.future.timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        );
      }
    },
  );
}

Future<List<String>> _readSentence(StreamIterator<int> input) async {
  final words = <String>[];
  while (true) {
    final first = await _next(input);
    final length = (first & 0x80) == 0
        ? first
        : (first & 0xc0) == 0x80
        ? ((first & 0x3f) << 8) | await _next(input)
        : throw StateError('Unexpected test frame length.');
    if (length == 0) return words;
    final bytes = <int>[];
    for (var i = 0; i < length; i++) {
      bytes.add(await _next(input));
    }
    words.add(utf8.decode(bytes));
  }
}

Future<int> _next(StreamIterator<int> input) async {
  if (!await input.moveNext().timeout(const Duration(seconds: 2))) {
    throw StateError('Client closed the test socket.');
  }
  return input.current;
}

List<int> _sentence(List<String> words) => [
  for (final word in words) ..._word(word),
  0,
];

List<int> _word(String word) {
  final bytes = utf8.encode(word);
  return [bytes.length, ...bytes];
}
