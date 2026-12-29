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

class RouterOsCommandResult {
  const RouterOsCommandResult({
    required this.records,
    required this.done,
    required this.isEmpty,
  });

  final List<Map<String, String>> records;
  final Map<String, String> done;

  /// True when RouterOS 7.18+ emitted an explicit `!empty` reply.
  final bool isEmpty;
}

abstract interface class RouterOsApiClient {
  Future<RouterOsV6Session> connect({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  });

  Future<RouterOsSystemInfo> testConnection({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  });
}

class RouterOsException implements Exception {
  const RouterOsException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Native RouterOS v6 API client.
///
/// Supports plaintext login from RouterOS 6.43 and the legacy MD5
/// challenge-response fallback used by earlier v6 releases.
class RouterOsV6ApiClient implements RouterOsApiClient {
  const RouterOsV6ApiClient({
    this.connectTimeout = const Duration(seconds: 8),
    this.commandTimeout = const Duration(seconds: 8),
  });

  final Duration connectTimeout;
  final Duration commandTimeout;

  @override
  Future<RouterOsV6Session> connect({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  }) async {
    final targetHost = host.trim();
    if (targetHost.isEmpty ||
        username.trim().isEmpty ||
        port < 1 ||
        port > 65535) {
      throw const RouterOsException(
        'A valid router host and API port are required.',
      );
    }

    Socket? socket;
    RouterOsV6Session? session;
    try {
      socket = useTls
          ? await SecureSocket.connect(
              targetHost,
              port,
              timeout: connectTimeout,
            ).timeout(connectTimeout)
          : await Socket.connect(
              targetHost,
              port,
              timeout: connectTimeout,
            ).timeout(connectTimeout);
      session = RouterOsV6Session._(socket, commandTimeout);
      await session._login(username, password);
      return session;
    } on TimeoutException {
      await session?.close();
      socket?.destroy();
      throw const RouterOsException('RouterOS connection timed out.');
    } on HandshakeException {
      await session?.close();
      socket?.destroy();
      throw const RouterOsException(
        'RouterOS TLS certificate validation failed.',
      );
    } on SocketException catch (error) {
      await session?.close();
      socket?.destroy();
      throw RouterOsException('RouterOS network error: ${error.message}');
    } on FormatException {
      await session?.close();
      socket?.destroy();
      throw const RouterOsException('RouterOS returned malformed UTF-8 data.');
    } catch (_) {
      await session?.close();
      socket?.destroy();
      rethrow;
    }
  }

  @override
  Future<RouterOsSystemInfo> testConnection({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  }) => _testRouterConnection(
    this,
    host: host,
    port: port,
    username: username,
    password: password,
    useTls: useTls,
    expectedMajorVersion: 6,
  );
}

/// RouterOS v7 client. The binary API framing and authenticated session are
/// shared with v6; v7-specific reply handling includes the `!empty` marker
/// introduced in RouterOS 7.18.
class RouterOsV7ApiClient implements RouterOsApiClient {
  const RouterOsV7ApiClient({
    this.connectTimeout = const Duration(seconds: 8),
    this.commandTimeout = const Duration(seconds: 8),
  });

  final Duration connectTimeout;
  final Duration commandTimeout;

  RouterOsV6ApiClient get _transport => RouterOsV6ApiClient(
    connectTimeout: connectTimeout,
    commandTimeout: commandTimeout,
  );

  @override
  Future<RouterOsV6Session> connect({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  }) => _transport.connect(
    host: host,
    port: port,
    username: username,
    password: password,
    useTls: useTls,
  );

  @override
  Future<RouterOsSystemInfo> testConnection({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  }) => _testRouterConnection(
    this,
    host: host,
    port: port,
    username: username,
    password: password,
    useTls: useTls,
    expectedMajorVersion: 7,
  );
}

/// Version-aware client used by the application until the router's version is
/// known. It accepts supported v6 and v7 releases without probing twice.
class RouterOsAutoApiClient implements RouterOsApiClient {
  const RouterOsAutoApiClient({
    this.connectTimeout = const Duration(seconds: 8),
    this.commandTimeout = const Duration(seconds: 8),
  });

  final Duration connectTimeout;
  final Duration commandTimeout;

  RouterOsV6ApiClient get _transport => RouterOsV6ApiClient(
    connectTimeout: connectTimeout,
    commandTimeout: commandTimeout,
  );

  @override
  Future<RouterOsV6Session> connect({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  }) => _transport.connect(
    host: host,
    port: port,
    username: username,
    password: password,
    useTls: useTls,
  );

  @override
  Future<RouterOsSystemInfo> testConnection({
    required String host,
    required int port,
    required String username,
    required String password,
    required bool useTls,
  }) => _testRouterConnection(
    this,
    host: host,
    port: port,
    username: username,
    password: password,
    useTls: useTls,
  );
}

Future<RouterOsSystemInfo> _testRouterConnection(
  RouterOsApiClient client, {
  required String host,
  required int port,
  required String username,
  required String password,
  required bool useTls,
  int? expectedMajorVersion,
}) async {
  final session = await client.connect(
    host: host,
    port: port,
    username: username,
    password: password,
    useTls: useTls,
  );
  try {
    final identityResult = await session.execute(
      '/system/identity/print',
      arguments: const {'.proplist': 'name'},
    );
    final resourceResult = await session.execute(
      '/system/resource/print',
      arguments: const {'.proplist': 'version,uptime'},
    );
    final identity = identityResult.records.isEmpty
        ? null
        : identityResult.records.first['name'];
    final version = resourceResult.records.isEmpty
        ? null
        : resourceResult.records.first['version'];
    final uptime = resourceResult.records.isEmpty
        ? null
        : resourceResult.records.first['uptime'];
    if (identity == null ||
        identity.isEmpty ||
        version == null ||
        version.isEmpty ||
        uptime == null ||
        uptime.isEmpty) {
      throw const RouterOsException(
        'RouterOS did not return the required identity and resource fields.',
      );
    }
    final majorVersion = int.tryParse(version.split('.').first);
    if (expectedMajorVersion != null && majorVersion != expectedMajorVersion) {
      throw RouterOsException(
        'This client supports RouterOS v$expectedMajorVersion only.',
      );
    }
    if (expectedMajorVersion == null &&
        majorVersion != 6 &&
        majorVersion != 7) {
      throw RouterOsException('Unsupported RouterOS version: $version.');
    }
    return RouterOsSystemInfo(
      identity: identity,
      version: version,
      uptime: uptime,
    );
  } finally {
    await session.close();
  }
}

class RouterOsProtocol {
  const RouterOsProtocol._();

  static const maxWordBytes = 16 * 1024 * 1024;
  static const maxReplyBytes = 32 * 1024 * 1024;
  static const maxReplySentences = 10000;
  static const maxSentenceWords = 1024;

  static Uint8List encodeWord(String word) {
    final bytes = utf8.encode(word);
    final length = bytes.length;
    if (length > maxWordBytes) {
      throw const RouterOsException('RouterOS API word is too large.');
    }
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

class RouterOsV6Session {
  RouterOsV6Session._(this._socket, this._timeout)
    : _input = StreamIterator<int>(_socket.expand((chunk) => chunk));

  final Socket _socket;
  final Duration _timeout;
  final StreamIterator<int> _input;

  bool _closed = false;
  bool _executing = false;

  Future<void> _login(String username, String password) async {
    final initialReply = await _sendAndRead([
      '/login',
      '=name=$username',
      '=password=$password',
    ]);
    _throwIfTrapped(initialReply, 'RouterOS authentication failed.');
    _requireDone(initialReply, 'RouterOS did not complete authentication.');

    final challenge = initialReply.firstWhere(
      (reply) => reply.containsKey('ret'),
      orElse: () => const <String, String>{},
    )['ret'];
    if (challenge == null) return;

    final challengeBytes = _decodeChallenge(challenge);
    final digest = md5.convert([
      0,
      ...utf8.encode(password),
      ...challengeBytes,
    ]);
    final legacyReply = await _sendAndRead([
      '/login',
      '=name=$username',
      '=response=00$digest',
    ]);
    _throwIfTrapped(legacyReply, 'RouterOS legacy authentication failed.');
    _requireDone(
      legacyReply,
      'RouterOS did not complete legacy authentication.',
    );
  }

  Future<RouterOsCommandResult> execute(
    String command, {
    Map<String, String> arguments = const {},
    List<String> queries = const [],
  }) async {
    if (_closed) throw const RouterOsException('RouterOS session is closed.');
    if (_executing) {
      throw const RouterOsException(
        'Concurrent commands are not supported on a RouterOS session.',
      );
    }
    if (!command.startsWith('/')) {
      throw const RouterOsException('RouterOS commands must start with /.');
    }
    if (queries.any((query) => !query.startsWith('?'))) {
      throw const RouterOsException('RouterOS query words must start with ?.');
    }
    if (arguments.keys.any((key) => key.isEmpty || key.contains('='))) {
      throw const RouterOsException('RouterOS argument names are invalid.');
    }

    _executing = true;
    try {
      final words = [
        command,
        for (final entry in arguments.entries) '=${entry.key}=${entry.value}',
        ...queries,
      ];
      final replies = await _sendAndRead(words);
      _throwIfTrapped(replies, 'RouterOS rejected the command.');
      final done = replies.firstWhere(
        (reply) => reply.containsKey('!done'),
        orElse: () => const <String, String>{},
      );
      if (done.isEmpty) {
        throw const RouterOsException('RouterOS did not complete the command.');
      }
      return RouterOsCommandResult(
        isEmpty: replies.any((reply) => reply.containsKey('!empty')),
        records: List.unmodifiable(
          replies
              .where((reply) => reply.containsKey('!re'))
              .map(Map<String, String>.unmodifiable),
        ),
        done: Map.unmodifiable(done),
      );
    } on TimeoutException {
      throw const RouterOsException('RouterOS API command timed out.');
    } on SocketException catch (error) {
      throw RouterOsException('RouterOS network error: ${error.message}');
    } on FormatException {
      throw const RouterOsException('RouterOS returned malformed UTF-8 data.');
    } finally {
      _executing = false;
    }
  }

  Future<void> _send(List<String> words) async {
    final bytes = BytesBuilder(copy: false);
    for (final word in words) {
      bytes.add(RouterOsProtocol.encodeWord(word));
    }
    bytes.addByte(0);
    _socket.add(bytes.takeBytes());
    await _socket.flush().timeout(_timeout);
  }

  Future<List<Map<String, String>>> _sendAndRead(List<String> words) async {
    await _send(words);
    return _readReply().timeout(_timeout);
  }

  Future<List<Map<String, String>>> _readReply() async {
    final replies = <Map<String, String>>[];
    var totalBytes = 0;
    while (true) {
      final words = await _readSentence();
      if (words.isEmpty) continue;
      totalBytes += words.fold<int>(
        0,
        (total, word) => total + utf8.encode(word).length,
      );
      if (totalBytes > RouterOsProtocol.maxReplyBytes ||
          replies.length >= RouterOsProtocol.maxReplySentences) {
        throw const RouterOsException(
          'RouterOS API reply exceeds the safety limit.',
        );
      }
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
      // RouterOS 7.18+ may emit !empty before !done for an empty result.
      // Keep reading until !done so the next command remains in sync.
      if (reply.containsKey('!fatal')) {
        throw RouterOsException(
          reply['message'] ?? 'RouterOS closed the API session.',
        );
      }
      if (reply.containsKey('!done')) return replies;
    }
  }

  Future<List<String>> _readSentence() async {
    final words = <String>[];
    var sentenceBytes = 0;
    while (true) {
      final length = await _readLength();
      if (length == 0) return words;
      if (length > RouterOsProtocol.maxWordBytes) {
        throw const RouterOsException(
          'RouterOS API word exceeds the safety limit.',
        );
      }
      sentenceBytes += length;
      if (sentenceBytes > RouterOsProtocol.maxReplyBytes ||
          words.length >= RouterOsProtocol.maxSentenceWords) {
        throw const RouterOsException(
          'RouterOS API sentence exceeds the safety limit.',
        );
      }
      final bytes = Uint8List(length);
      for (var i = 0; i < length; i++) {
        bytes[i] = await _readByte();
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
    if (!await _input.moveNext().timeout(_timeout)) {
      throw const RouterOsException('RouterOS closed the API connection.');
    }
    return _input.current;
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _socket.destroy();
    await _input.cancel();
  }

  void _throwIfTrapped(
    List<Map<String, String>> replies,
    String fallbackMessage,
  ) {
    for (final reply in replies) {
      if (reply.containsKey('!trap')) {
        throw RouterOsException(reply['message'] ?? fallbackMessage);
      }
    }
  }

  void _requireDone(List<Map<String, String>> replies, String message) {
    if (!replies.any((reply) => reply.containsKey('!done'))) {
      throw RouterOsException(message);
    }
  }

  List<int> _decodeChallenge(String challenge) {
    if (challenge.length != 32 ||
        !RegExp(r'^[0-9a-fA-F]{32}$').hasMatch(challenge)) {
      throw const RouterOsException(
        'RouterOS returned an invalid legacy login challenge.',
      );
    }
    return [
      for (var i = 0; i < challenge.length; i += 2)
        int.parse(challenge.substring(i, i + 2), radix: 16),
    ];
  }
}
