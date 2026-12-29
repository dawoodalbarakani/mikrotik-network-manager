import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/presentation/view_models/router_management_view_model.dart';

void main() {
  group('RouterManagementViewModel', () {
    test('adds a normalized router profile without claiming connectivity', () {
      final viewModel = RouterManagementViewModel();

      viewModel.addRouter(
        name: '  Office Router ',
        address: '  192.168.88.1 ',
        apiPort: '8728',
        username: ' admin ',
      );

      expect(viewModel.state.routers, hasLength(1));
      expect(viewModel.state.routers.single.name, 'Office Router');
      expect(viewModel.state.routers.single.address, '192.168.88.1');
      expect(viewModel.state.routers.single.username, 'admin');
      expect(viewModel.state.routers.single.isConnectionVerified, isFalse);
      viewModel.dispose();
    });

    test('rejects invalid API ports', () {
      final viewModel = RouterManagementViewModel();

      expect(
        () => viewModel.addRouter(
          name: 'Office',
          address: '192.168.88.1',
          apiPort: '70000',
          username: 'admin',
        ),
        throwsA(isA<FormatException>()),
      );
      expect(viewModel.state.routers, isEmpty);
      viewModel.dispose();
    });

    test('rejects duplicate address and port pairs', () {
      final viewModel = RouterManagementViewModel();
      final input = {
        'name': 'Office',
        'address': '192.168.88.1',
        'apiPort': '8728',
        'username': 'admin',
      };

      viewModel.addRouter(
        name: input['name']!,
        address: input['address']!,
        apiPort: input['apiPort']!,
        username: input['username']!,
      );

      expect(
        () => viewModel.addRouter(
          name: 'Office copy',
          address: '192.168.88.1',
          apiPort: '8728',
          username: 'admin',
        ),
        throwsA(isA<FormatException>()),
      );
      viewModel.dispose();
    });
  });
}
