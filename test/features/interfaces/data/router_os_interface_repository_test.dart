import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/interfaces/data/router_os_interface_repository.dart';
import 'package:mikrotik_network_manager/features/routers/data/router_os_api_client.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_credential_store.dart';

void main() {
  test('reads real interface records and one-shot traffic counters', () async {
    final interfaces = await _withPeer(
      (peer) async {
        expect(await peer.readSentence(), [
          '/login',
          '=name=admin',
          '=password=secret',
        ]);
        await peer.send(['!done']);
        expect(await peer.readSentence(), [
          '/interface/print',
          '=.proplist=name,type,disabled,running,mtu,mac-address,comment',
        ]);
        await peer.send([
          '!re',
          '=name=ether1',
          '=type=ether',
          '=disabled=false',
          '=running=true',
          '=mtu=1500',
          '=mac-address=AA:BB:CC:DD:EE:FF',
          '=comment=WAN',
        ]);
        await peer.send([
          '!re',
          '=name=bridge',
          '=type=bridge',
          '=disabled=false',
          '=running=true',
        ]);
        await peer.send(['!done']);
        expect(await peer.readSentence(), [
          '/interface/monitor-traffic',
          '=interface=ether1',
          '=once=',
        ]);
        await peer.send([
          '!re',
          '=name=ether1',
          '=rx-bits-per-second=1200',
          '=tx-bits-per-second=3400',
        ]);
        await peer.send(['!done']);
        expect(await peer.readSentence(), [
          '/interface/monitor-traffic',
          '=interface=bridge',
          '=once=',
        ]);
        await peer.send([
          '!re',
          '=name=bridge',
          '=rx-bits-per-second=0',
          '=tx-bits-per-second=0',
        ]);
        await peer.send(['!done']);
      },
      (port) => RouterOsInterfaceRepository(
        const RouterOsAutoApiClient(),
        _Credentials(),
      ).fetch(_router(port)),
    );
    expect(interfaces, hasLength(2));
    expect(interfaces.first.name, 'ether1');
    expect(interfaces.first.isRunning, isTrue);
    expect(interfaces.first.rxBitsPerSecond, 1200);
    expect(interfaces.first.txBitsPerSecond, 3400);
    expect(interfaces.last.rxBitsPerSecond, 0);
  });

  test('does not connect when credentials are missing', () async {
    final repository = RouterOsInterfaceRepository(
      const RouterOsAutoApiClient(),
      _Credentials(missing: true),
    );
    await expectLater(
      repository.fetch(_router(8728)),
      throwsA(isA<StateError>()),
    );
  });
}

RouterProfile _router(int port) => RouterProfile(
  id: 1,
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
