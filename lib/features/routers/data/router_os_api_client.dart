import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class RouterOsSystemInfo {
  const RouterOsSystemInfo({
    required this.identity,
    required this.version,
    required this.uptime,
  });

  final String identity;
  final String version;
  final String uptime;
}

class RouterOsException implements Exception {
  const RouterOsException(this.message);
  final String message;
  @override
  String toString() => message;
}

class RouterOsApiClient {
  const RouterOsApiClient({
    this.connectTimeout = const Duration(seconds: 8),
    this.commandTimeout = const Duration(seconds: 8),
  });

  final Duration connectTimeout;
  final Duration commandTimeout;

  Future<RouterOsSystemInfo> testConnection({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  }) async {
    if (host.trim().isEmpty || port < 1 || port > 65535) {
      throw const RouterOsException(
        'A valid router host and API port are required.',
      );
    }
    Socket? socket;
    try {
      socket = useTls
          ? await SecureSocket.connect(host, port, timeout: connectTimeout)
          : await Socket.connect(host, port, timeout: connectTimeout);
      final session = _RouterOsSession(socket, commandTimeout);
      await session.login(username, password);
      final identity = await session.command('/system/identity/print');
      final resource = await session.command('/system/resource/print');
      return RouterOsSystemInfo(
        identity: identity['name'] ?? host,
        version: resource['version'] ?? 'Unknown',
        uptime: resource['uptime'] ?? 'Unknown',
      );
    } on TimeoutException {
      throw const RouterOsException('RouterOS API request timed out.');
    } on SocketException catch (error) {
      throw RouterOsException('RouterOS network error: ${error.message}');
    } finally {
      socket?.destroy();
    }
  }
}

class RouterOsProtocol {
  const RouterOsProtocol._();

  static Uint8List encodeWord(String word) {
    final bytes = utf8.encode(word);
    final length = bytes.length;
    if (length < 0x80) {
      return Uint8List.fromList([length, ...bytes]);
    }
    if (length < 0x4000) {
      return Uint8List.fromList([
        (length >> 8) | 0x80,
        length & 0xff,
        ...bytes,
      ]);
    }
    if (length < 0x200000) {
      return Uint8List.fromList([
        (length >> 16) | 0xc0,
        (length >> 8) & 0xff,
        length & 0xff,
        ...bytes,
      ]);
    }
    if (length < 0x10000000) {
      return Uint8List.fromList([
        (length >> 24) | 0xe0,
        (length >> 16) & 0xff,
        (length >> 8) & 0xff,
        length & 0xff,
        ...bytes,
      ]);
    }
    return Uint8List.fromList([0xf0, ..._int32(length), ...bytes]);
  }

  static List<int> _int32(int value) => [
    (value >> 24) & 0xff,
    (value >> 16) & 0xff,
    (value >> 8) & 0xff,
    value & 0xff,
  ];
}

class _RouterOsSession {
  _RouterOsSession(this.socket, this.timeout)
    : _input = StreamIterator<int>(socket.expand((chunk) => chunk));

  final Socket socket;
  final Duration timeout;
  final StreamIterator<int> _input;

  Future<void> login(String username, String password) async {
    await _send(['/login', '=name=$username', '=password=$password']);
    final response = await _readReply().timeout(timeout);
    if (response.any((reply) => reply.containsKey('!trap'))) {
      throw RouterOsException(
        response.firstWhere((reply) => reply.containsKey('!trap'))['message'] ??
            'RouterOS authentication failed.',
      );
    }
    final challenge = response.first['ret'];
    if (challenge == null) return;

    final challengeBytes = <int>[
      0,
      ...utf8.encode(password),
      ..._hex(challenge),
    ];
    final responseHash = '00${md5.convert(challengeBytes)}';
    await _send(['/login', '=name=$username', '=response=$responseHash']);
    final legacyReply = await _readReply().timeout(timeout);
    if (legacyReply.first['!trap'] != null) {
      throw RouterOsException(
        legacyReply.first['message'] ?? 'RouterOS authentication failed.',
      );
    }
  }

  Future<Map<String, String>> command(String path) async {
    final replies = await _sendAndRead([path]);
    for (final reply in replies) {
      if (reply['!trap'] != null) {
        throw RouterOsException(
          reply['message'] ?? 'RouterOS rejected the command.',
        );
      }
      if (reply['!re'] != null) return reply;
    }
    return const {};
  }

  Future<void> _send(List<String> words) async {
    final bytes = BytesBuilder(copy: false);
    for (final word in words) {
      bytes.add(RouterOsProtocol.encodeWord(word));
    }
    bytes.addByte(0);
    socket.add(bytes.takeBytes());
    await socket.flush().timeout(timeout);
  }

  Future<List<Map<String, String>>> _sendAndRead(List<String> words) async {
    await _send(words);
    return _readReply().timeout(timeout);
  }

  Future<List<Map<String, String>>> _readReply() async {
    final replies = <Map<String, String>>[];
    while (true) {
      final words = await _readSentence();
      if (words.isEmpty) continue;
      final reply = <String, String>{};
      for (final word in words) {
        if (word.startsWith('!')) {
          reply[word] = word;
        } else if (word.startsWith('=')) {
          final separator = word.indexOf('=', 1);
          if (separator > 1) {
            reply[word.substring(1, separator)] = word.substring(separator + 1);
          }
        }
      }
      replies.add(reply);
      if (reply.containsKey('!fatal')) {
        throw RouterOsException(
          reply['message'] ?? 'RouterOS closed the session.',
        );
      }
      if (reply.containsKey('!done')) return replies;
    }
  }

  Future<List<String>> _readSentence() async {
    final words = <String>[];
    while (true) {
      final length = await _readLength();
      if (length == 0) return words;
      if (length > 16 * 1024 * 1024) {
        throw const RouterOsException(
          'RouterOS API word exceeds the safety limit.',
        );
      }
      final bytes = <int>[];
      for (var i = 0; i < length; i++) {
        bytes.add(await _readByte());
      }
      words.add(utf8.decode(bytes, allowMalformed: false));
    }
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
    if (first == 0xf0) {
      return ((await _readByte()) << 24) |
          ((await _readByte()) << 16) |
          ((await _readByte()) << 8) |
          await _readByte();
    }
    throw const RouterOsException('Invalid RouterOS API length prefix.');
  }

  Future<int> _readByte() async {
    if (!await _input.moveNext().timeout(timeout)) {
      throw const RouterOsException('RouterOS closed the connection.');
    }
    return _input.current;
  }

  List<int> _hex(String value) {
    if (value.length.isOdd || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(value)) {
      throw const RouterOsException(
        'RouterOS returned an invalid login challenge.',
      );
    }
    return [
      for (var i = 0; i < value.length; i += 2)
        int.parse(value.substring(i, i + 2), radix: 16),
    ];
  }
}
