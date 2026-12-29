// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/dashboard/domain/entities/router_system_metrics.dart';
import 'package:mikrotik_network_manager/features/dashboard/domain/repositories/router_system_repository.dart';
import 'package:mikrotik_network_manager/features/dashboard/presentation/view_models/dashboard_view_model.dart';
import 'package:mikrotik_network_manager/features/dashboard/presentation/views/dashboard_page.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';
import 'package:mikrotik_network_manager/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows live router metrics without fabricated fallback values', (
    tester,
  ) async {
    final router = RouterProfile(
      id: 7,
      name: 'Office router',
      address: '192.0.2.10',
      apiPort: 8728,
      username: 'admin',
    );
    final viewModel = DashboardViewModel(
      _RouterRepository(router),
      _SystemRepository(),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DashboardPage(viewModel: viewModel),
      ),
    );

    expect(find.text('Live system overview'), findsOneWidget);
    expect(find.textContaining('Office router'), findsOneWidget);
    expect(find.text('Core Router'), findsOneWidget);
    expect(find.text('27%'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('RouterOS 7.18.2'), findsNWidgets(2));
  });
}

class _RouterRepository implements RouterRepository {
  _RouterRepository(this.router);
  final RouterProfile router;
  @override
  Future<List<RouterProfile>> getAll() async => [router];
  @override
  Future<RouterProfile> add(RouterProfile router) => throw UnimplementedError();
  @override
  Future<void> remove(int id) => throw UnimplementedError();
}

class _SystemRepository implements RouterSystemRepository {
  @override
  Future<RouterSystemMetrics> fetch(RouterProfile router) async =>
      RouterSystemMetrics.fromApiRecord(
        identity: 'Core Router',
        resource: const {
          'version': '7.18.2',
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
}
