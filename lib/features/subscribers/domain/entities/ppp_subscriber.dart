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
    this.id,
    this.profile,
    this.comment,
    this.callerId,
    this.remoteAddress,
    this.localAddress,
  });

  /// RouterOS internal identifier. Never use the username as a mutation key.
  final String? id;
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

/// Transient form data. Passwords are sent directly to RouterOS and are never
/// persisted by this application.
@immutable
class PppSubscriberDraft {
  const PppSubscriberDraft({
    required this.name,
    required this.service,
    this.password,
    this.profile,
    this.comment,
    this.callerId,
    this.remoteAddress,
    this.localAddress,
    this.isDisabled = false,
  });

  final String name;
  final String service;
  final String? password;
  final String? profile;
  final String? comment;
  final String? callerId;
  final String? remoteAddress;
  final String? localAddress;
  final bool isDisabled;
}
