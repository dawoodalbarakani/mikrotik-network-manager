import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/dashboard/domain/entities/router_system_metrics.dart';
import 'package:mikrotik_network_manager/features/dashboard/domain/repositories/router_system_repository.dart';
import 'package:mikrotik_network_manager/features/dashboard/presentation/view_models/dashboard_view_model.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';

void main() {
  group('DashboardViewModel', () {
    test('loads the first saved router and its live metrics', () async {
      final router = RouterProfile(
        id: 1,
        name: 'Main router',
        address: '192.0.2.1',
        apiPort: 8728,
        username: 'admin',
      );
      final metrics = _metrics('Main router');
      final viewModel = DashboardViewModel(
        _FakeRouterRepository([router]),
        _FakeSystemRepository({1: metrics}),
      );
      addTearDown(viewModel.dispose);

      await viewModel.load();

      expect(viewModel.state.routers, [router]);
      expect(viewModel.state.selectedRouterId, 1);
      expect(viewModel.state.metrics, metrics);
      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.errorMessage, isNull);
    });

    test(
      'does not invent live metrics when no routers are configured',
      () async {
        final viewModel = DashboardViewModel(
          _FakeRouterRepository([]),
          _FakeSystemRepository({}),
        );
        addTearDown(viewModel.dispose);

        await viewModel.load();

        expect(viewModel.state.routers, isEmpty);
        expect(viewModel.state.metrics, isNull);
        expect(viewModel.state.selectedRouterId, isNull);
      },
    );

    test('retains the last successful metrics when a refresh fails', () async {
      final router = RouterProfile(
        id: 1,
        name: 'Main router',
        address: '192.0.2.1',
        apiPort: 8728,
        username: 'admin',
      );
      final repository = _FakeSystemRepository({1: _metrics('Main router')});
      final viewModel = DashboardViewModel(
        _FakeRouterRepository([router]),
        repository,
      );
      addTearDown(viewModel.dispose);
      await viewModel.load();
      repository.failure = StateError('Router unavailable');

      await viewModel.refresh();

      expect(viewModel.state.metrics, isNotNull);
      expect(viewModel.state.errorMessage, isNotNull);
      expect(viewModel.state.isRefreshing, isFalse);
    });

    test('selecting another router loads only that router metrics', () async {
      final routers = [
        RouterProfile(
          id: 1,
          name: 'A',
          address: '192.0.2.1',
          apiPort: 8728,
          username: 'admin',
        ),
        RouterProfile(
          id: 2,
          name: 'B',
          address: '192.0.2.2',
          apiPort: 8728,
          username: 'admin',
        ),
      ];
      final repository = _FakeSystemRepository({
        1: _metrics('A'),
        2: _metrics('B'),
      });
      final viewModel = DashboardViewModel(
        _FakeRouterRepository(routers),
        repository,
      );
      addTearDown(viewModel.dispose);
      await viewModel.load();

      await viewModel.selectRouter(2);

      expect(viewModel.state.selectedRouterId, 2);
      expect(viewModel.state.metrics?.identity, 'B');
      expect(repository.requestedRouterIds, [1, 2]);
    });
  });
}

RouterSystemMetrics _metrics(String identity) =>
    RouterSystemMetrics.fromApiRecord(
      identity: identity,
      resource: const {
        'version': '7.18.2',
        'uptime': '1d02:00:00',
        'cpu-load': '12',
        'free-memory': '512',
        'total-memory': '1024',
      },
    );

class _FakeRouterRepository implements RouterRepository {
  _FakeRouterRepository(this.routers);
  final List<RouterProfile> routers;
  @override
  Future<List<RouterProfile>> getAll() async => routers;
  @override
  Future<RouterProfile> add(RouterProfile router) => throw UnimplementedError();
  @override
  Future<void> remove(int id) => throw UnimplementedError();
}

class _FakeSystemRepository implements RouterSystemRepository {
  _FakeSystemRepository(this.metricsByRouterId);
  final Map<int, RouterSystemMetrics> metricsByRouterId;
  final List<int> requestedRouterIds = [];
  Object? failure;

  @override
  Future<RouterSystemMetrics> fetch(RouterProfile router) async {
    requestedRouterIds.add(router.id!);
    if (failure != null) throw failure!;
    return metricsByRouterId[router.id]!;
  }
}
