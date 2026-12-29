import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/interfaces/domain/entities/network_interface.dart';
import 'package:mikrotik_network_manager/features/interfaces/domain/repositories/network_interface_repository.dart';
import 'package:mikrotik_network_manager/features/interfaces/presentation/view_models/network_interfaces_view_model.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';

void main() {
  test(
    'loads interfaces for the first saved router and refreshes snapshot',
    () async {
      final router = RouterProfile(
        id: 3,
        name: 'Branch',
        address: '192.0.2.1',
        apiPort: 8728,
        username: 'admin',
      );
      final repository = _InterfacesRepository();
      final viewModel = NetworkInterfacesViewModel(
        _Routers(router),
        repository,
      );
      addTearDown(viewModel.dispose);

      await viewModel.load();
      expect(viewModel.state.selectedRouterId, 3);
      expect(viewModel.state.interfaces.single.name, 'ether1');
      expect(viewModel.state.lastUpdated, isNotNull);
      expect(repository.fetchCount, 1);

      await viewModel.refresh();
      expect(repository.fetchCount, 2);
    },
  );
}

class _Routers implements RouterRepository {
  _Routers(this.router);
  final RouterProfile router;
  @override
  Future<List<RouterProfile>> getAll() async => [router];
  @override
  Future<RouterProfile> add(RouterProfile router) => throw UnimplementedError();
  @override
  Future<void> remove(int id) => throw UnimplementedError();
}

class _InterfacesRepository implements NetworkInterfaceRepository {
  int fetchCount = 0;
  @override
  Future<List<NetworkInterface>> fetch(RouterProfile router) async {
    fetchCount++;
    return const [
      NetworkInterface(
        name: 'ether1',
        type: 'ether',
        isDisabled: false,
        isRunning: true,
        rxBitsPerSecond: 500,
      ),
    ];
  }
}
