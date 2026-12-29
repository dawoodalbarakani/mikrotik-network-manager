import 'package:flutter/foundation.dart';

@immutable
class RouterProfile {
  const RouterProfile({
    this.id,
    required this.name,
    required this.address,
    required this.apiPort,
    required this.username,
  });

  final int? id;
  final String name;
  final String address;
  final int apiPort;
  final String username;

  bool get isConnectionVerified => false;
}
