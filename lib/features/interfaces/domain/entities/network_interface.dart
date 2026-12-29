import 'package:flutter/foundation.dart';

@immutable
class NetworkInterface {
  const NetworkInterface({
    required this.name,
    required this.type,
    required this.isDisabled,
    required this.isRunning,
    this.mtu,
    this.macAddress,
    this.comment,
    this.rxBitsPerSecond,
    this.txBitsPerSecond,
  });

  final String name;
  final String type;
  final bool isDisabled;
  final bool isRunning;
  final int? mtu;
  final String? macAddress;
  final String? comment;
  final int? rxBitsPerSecond;
  final int? txBitsPerSecond;

  factory NetworkInterface.fromApiRecords({
    required Map<String, String> interface,
    Map<String, String>? traffic,
  }) => NetworkInterface(
    name: interface['name'] ?? 'Unknown',
    type: interface['type'] ?? 'unknown',
    isDisabled: interface['disabled'] == 'true',
    isRunning: interface['running'] == 'true',
    mtu: int.tryParse(interface['mtu'] ?? ''),
    macAddress: interface['mac-address'],
    comment: interface['comment'],
    rxBitsPerSecond: int.tryParse(traffic?['rx-bits-per-second'] ?? ''),
    txBitsPerSecond: int.tryParse(traffic?['tx-bits-per-second'] ?? ''),
  );
}
