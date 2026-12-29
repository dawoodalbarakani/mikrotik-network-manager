import 'package:flutter/foundation.dart';

@immutable
class RouterProfile {
  const RouterProfile({
    this.id,
    required this.name,
    required this.address,
    required this.apiPort,
    required this.username,
    this.useTls = false,
  });

  final int? id;
  final String name;
  final String address;
  final int apiPort;
  final String username;
  final bool useTls;

  bool get isConnectionVerified => false;
}
