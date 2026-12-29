import 'package:flutter/foundation.dart';

@immutable
class RouterSystemMetrics {
  const RouterSystemMetrics({
    required this.identity,
    required this.version,
    required this.uptime,
    this.cpuLoadPercent,
    this.freeMemoryBytes,
    this.totalMemoryBytes,
    this.boardName,
    this.platform,
    this.cpuCount,
    this.cpuFrequencyMhz,
  });

  factory RouterSystemMetrics.fromApiRecord({
    required String identity,
    required Map<String, String> resource,
  }) {
    final normalizedIdentity = identity.trim();
    final version = resource['version']?.trim() ?? '';
    final uptime = resource['uptime']?.trim() ?? '';
    if (normalizedIdentity.isEmpty || version.isEmpty || uptime.isEmpty) {
      throw const FormatException(
        'RouterOS did not return the required system information.',
      );
    }

    final cpu = int.tryParse(resource['cpu-load'] ?? '');
    final freeMemory = int.tryParse(resource['free-memory'] ?? '');
    final totalMemory = int.tryParse(resource['total-memory'] ?? '');
    return RouterSystemMetrics(
      identity: normalizedIdentity,
      version: version,
      uptime: uptime,
      cpuLoadPercent: cpu != null && cpu >= 0 && cpu <= 100 ? cpu : null,
      freeMemoryBytes: freeMemory != null && freeMemory >= 0
          ? freeMemory
          : null,
      totalMemoryBytes: totalMemory != null && totalMemory > 0
          ? totalMemory
          : null,
      boardName: _optional(resource['board-name']),
      platform: _optional(resource['platform']),
      cpuCount: _positiveInt(resource['cpu-count']),
      cpuFrequencyMhz: _positiveInt(resource['cpu-frequency']),
    );
  }

  final String identity;
  final String version;
  final String uptime;
  final int? cpuLoadPercent;
  final int? freeMemoryBytes;
  final int? totalMemoryBytes;
  final String? boardName;
  final String? platform;
  final int? cpuCount;
  final int? cpuFrequencyMhz;

  double? get memoryUsage {
    final total = totalMemoryBytes;
    final free = freeMemoryBytes;
    if (total == null || free == null || free > total) return null;
    return (total - free) / total;
  }

  static String? _optional(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  static int? _positiveInt(String? value) {
    final parsed = int.tryParse(value ?? '');
    return parsed != null && parsed > 0 ? parsed : null;
  }
}
