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

  /// RouterOS internal row identifier (for example, *1). Never use the
  /// username as a mutation identifier because usernames can be changed.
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

/// In-memory form data for a PPP secret. A null password on update means
/// "leave the existing password unchanged"; it is never persisted locally.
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
