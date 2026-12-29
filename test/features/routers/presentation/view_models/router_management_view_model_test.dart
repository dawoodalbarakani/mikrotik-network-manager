import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';
import 'package:mikrotik_network_manager/features/routers/presentation/view_models/router_management_view_model.dart';

import '../../../../helpers/fake_router_credential_store.dart';
import '../../../../helpers/fake_router_repository.dart';

void main() {
  group('RouterManagementViewModel', () {
    late FakeRouterRepository repository;
    late FakeRouterCredentialStore credentialStore;
    late RouterManagementViewModel viewModel;

    setUp(() {
      repository = FakeRouterRepository();
      credentialStore = FakeRouterCredentialStore();
      viewModel = RouterManagementViewModel(repository, credentialStore);
    });

    tearDown(() => viewModel.dispose());

    test('loads saved router profiles', () async {
      repository.routers.add(
        const RouterProfile(
          id: 1,
          name: 'Office',
          address: '192.168.88.1',
          apiPort: 8728,
          username: 'admin',
        ),
      );

      await viewModel.loadRouters();

      expect(viewModel.state.routers, hasLength(1));
      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.hasError, isFalse);
    });

    test('saves normalized metadata and password separately', () async {
      await viewModel.addRouter(
        name: '  Office Router ',
        address: ' 192.168.88.1 ',
        apiPort: '8728',
        username: ' admin ',
        password: 'router-secret',
      );

      expect(viewModel.state.routers, hasLength(1));
      expect(viewModel.state.routers.single.name, 'Office Router');
      expect(viewModel.state.routers.single.address, '192.168.88.1');
      expect(viewModel.state.routers.single.username, 'admin');
      expect(
        credentialStore.passwords[viewModel.state.routers.single.id],
        'router-secret',
      );
    });

    test('rolls back router metadata when secure storage fails', () async {
      credentialStore.failWrites = true;

      await expectLater(
        viewModel.addRouter(
          name: 'Office',
          address: '192.168.88.1',
          apiPort: '8728',
          username: 'admin',
          password: 'router-secret',
        ),
        throwsA(isA<StateError>()),
      );

      expect(repository.routers, isEmpty);
      expect(viewModel.state.routers, isEmpty);
    });

    test('rejects invalid API ports', () async {
      await expectLater(
        viewModel.addRouter(
          name: 'Office',
          address: '192.168.88.1',
          apiPort: '70000',
          username: 'admin',
          password: '',
        ),
        throwsA(isA<FormatException>()),
      );
      expect(repository.routers, isEmpty);
    });

    test('rejects duplicate endpoint pairs', () async {
      await viewModel.addRouter(
        name: 'Office',
        address: '192.168.88.1',
        apiPort: '8728',
        username: 'admin',
        password: '',
      );

      await expectLater(
        viewModel.addRouter(
          name: 'Office copy',
          address: '192.168.88.1',
          apiPort: '8728',
          username: 'admin',
          password: '',
        ),
        throwsA(isA<DuplicateRouterException>()),
      );

      expect(repository.routers, hasLength(1));
    });
  });
}
