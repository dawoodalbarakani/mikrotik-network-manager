import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/dashboard/domain/entities/router_system_metrics.dart';

void main() {
  group('RouterSystemMetrics.fromApiRecord', () {
    test('parses live CPU, memory, identity and hardware details', () {
      final metrics = RouterSystemMetrics.fromApiRecord(
        identity: 'Core Router',
        resource: const {
          'version': '7.18.2 (stable)',
          'uptime': '5d02:10:00',
          'cpu-load': '27',
          'free-memory': '805306368',
          'total-memory': '1073741824',
          'board-name': 'RB5009UG+S+',
          'platform': 'MikroTik',
          'cpu-count': '4',
          'cpu-frequency': '1400',
        },
      );

      expect(metrics.identity, 'Core Router');
      expect(metrics.version, '7.18.2 (stable)');
      expect(metrics.cpuLoadPercent, 27);
      expect(metrics.freeMemoryBytes, 805306368);
      expect(metrics.totalMemoryBytes, 1073741824);
      expect(metrics.memoryUsage, closeTo(0.25, 0.0001));
      expect(metrics.boardName, 'RB5009UG+S+');
      expect(metrics.cpuCount, 4);
    });

    test('keeps unavailable or malformed optional metrics unknown', () {
      final metrics = RouterSystemMetrics.fromApiRecord(
        identity: 'Router',
        resource: const {
          'version': '6.49.10',
          'uptime': '1d',
          'cpu-load': 'unknown',
          'free-memory': '-1',
          'total-memory': '0',
        },
      );

      expect(metrics.cpuLoadPercent, isNull);
      expect(metrics.freeMemoryBytes, isNull);
      expect(metrics.memoryUsage, isNull);
      expect(metrics.boardName, isNull);
    });

    test('rejects missing required live identity or resource fields', () {
      expect(
        () => RouterSystemMetrics.fromApiRecord(
          identity: '',
          resource: const {'version': '7.1', 'uptime': '1d'},
        ),
        throwsFormatException,
      );
      expect(
        () => RouterSystemMetrics.fromApiRecord(
          identity: 'Router',
          resource: const {'version': '', 'uptime': '1d'},
        ),
        throwsFormatException,
      );
    });
  });
}
