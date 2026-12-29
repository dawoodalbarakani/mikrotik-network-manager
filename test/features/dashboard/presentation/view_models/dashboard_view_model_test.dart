import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/dashboard/presentation/view_models/dashboard_view_model.dart';

void main() {
  test('starts without claiming a router is configured', () {
    final viewModel = DashboardViewModel();
    expect(viewModel.state.routerStatus, RouterConnectionStatus.notConfigured);
    viewModel.dispose();
  });

  test('can be disposed', () {
    final viewModel = DashboardViewModel();
    expect(viewModel.dispose, returnsNormally);
  });
}
