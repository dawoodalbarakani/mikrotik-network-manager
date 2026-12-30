import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';
import 'package:mikrotik_network_manager/features/subscribers/domain/entities/ppp_subscriber.dart';
import 'package:mikrotik_network_manager/features/subscribers/domain/repositories/subscriber_repository.dart';
import 'package:mikrotik_network_manager/features/subscribers/presentation/view_models/subscribers_view_model.dart';

void main() {
  test('loads PPP subscribers and reports active session count', () async {
    final router = RouterProfile(
      id: 2,
      name: 'Office',
      address: '192.0.2.1',
      apiPort: 8728,
      username: 'admin',
    );
    final repository = _SubscriberRepository();
    final viewModel = SubscribersViewModel(
      _RouterRepository(router),
      repository,
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.state.subscribers.single.name, 'alice');
    expect(viewModel.state.activeSessionCount, 1);
    expect(viewModel.state.lastUpdated, isNotNull);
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

class _SubscriberRepository implements SubscriberRepository {
  @override
  Future<List<PppSubscriber>> fetch(RouterProfile router) async => const [
    PppSubscriber(
      name: 'alice',
      service: 'pppoe',
      isDisabled: false,
      activeSessions: [PppActiveSession(service: 'pppoe', address: '10.0.0.2')],
    ),
  ];

  @override
  Future<void> create(RouterProfile router, PppSubscriberDraft draft) async {}

  @override
  Future<void> update(
    RouterProfile router,
    String id,
    PppSubscriberDraft draft,
  ) async {}

  @override
  Future<void> setDisabled(
    RouterProfile router,
    String id,
    bool disabled,
  ) async {}

  @override
  Future<void> delete(RouterProfile router, String id) async {}
}
