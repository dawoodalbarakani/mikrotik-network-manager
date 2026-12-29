import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';

class FakeRouterRepository implements RouterRepository {
  FakeRouterRepository({List<RouterProfile> initialRouters = const []})
    : routers = [...initialRouters];

  final List<RouterProfile> routers;
  int _nextId = 1;

  @override
  Future<List<RouterProfile>> getAll() async => List.unmodifiable(routers);

  @override
  Future<RouterProfile> add(RouterProfile router) async {
    final duplicate = routers.any(
      (existing) =>
          existing.address.toLowerCase() == router.address.toLowerCase() &&
          existing.apiPort == router.apiPort,
    );
    if (duplicate) throw const DuplicateRouterException();

    final saved = RouterProfile(
      id: _nextId++,
      name: router.name,
      address: router.address,
      apiPort: router.apiPort,
      username: router.username,
      useTls: router.useTls,
    );
    routers.add(saved);
    return saved;
  }

  @override
  Future<void> remove(int id) async {
    routers.removeWhere((router) => router.id == id);
  }
}
