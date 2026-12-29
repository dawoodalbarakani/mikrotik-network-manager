import 'package:flutter/foundation.dart';

@immutable
class PppActiveSession {
  const PppActiveSession({
    required this.service,
    this.callerId,
    this.address,
    this.uptime,
    this.sessionId,
  });

  final String service;
  final String? callerId;
  final String? address;
  final String? uptime;
  final String? sessionId;
}

@immutable
class PppSubscriber {
  const PppSubscriber({
    required this.name,
    required this.service,
    required this.isDisabled,
    required this.activeSessions,
    this.profile,
    this.comment,
    this.callerId,
    this.remoteAddress,
    this.localAddress,
  });

  final String name;
  final String service;
  final bool isDisabled;
  final String? profile;
  final String? comment;
  final String? callerId;
  final String? remoteAddress;
  final String? localAddress;
  final List<PppActiveSession> activeSessions;

  bool get isActive => activeSessions.isNotEmpty;
}
