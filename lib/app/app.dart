import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../features/dashboard/data/router_os_system_repository.dart';
import '../features/interfaces/data/router_os_interface_repository.dart';
import '../features/interfaces/presentation/view_models/network_interfaces_view_model.dart';
import '../features/subscribers/data/router_os_subscriber_repository.dart';
import '../features/subscribers/presentation/view_models/subscribers_view_model.dart';
import '../features/dashboard/presentation/view_models/dashboard_view_model.dart';
import '../features/routers/domain/entities/router_profile.dart';
import '../features/routers/domain/repositories/router_credential_store.dart';
import '../features/routers/domain/repositories/router_repository.dart';
import '../features/routers/data/router_os_api_client.dart';
import '../features/routers/data/router_os_connection_tester.dart';
import '../features/routers/presentation/view_models/router_management_view_model.dart';
import '../l10n/generated/app_localizations.dart';
import 'navigation/app_router.dart';
import 'navigation/app_routes.dart';
import 'theme/app_theme.dart';

class MikroTikManagerApp extends StatefulWidget {
  const MikroTikManagerApp({
    required this.routerRepository,
    required this.routerCredentialStore,
    super.key,
  });

  final RouterRepository routerRepository;
  final RouterCredentialStore routerCredentialStore;

  @override
  State<MikroTikManagerApp> createState() => _MikroTikManagerAppState();
}

class _MikroTikManagerAppState extends State<MikroTikManagerApp> {
  late final RouterManagementViewModel _routerViewModel;
  late final DashboardViewModel _dashboardViewModel;
  late final NetworkInterfacesViewModel _interfacesViewModel;
  late final SubscribersViewModel _subscribersViewModel;
  List<RouterProfile> _lastDashboardRouterSnapshot = const [];

  @override
  void initState() {
    super.initState();
    EasyLoading.instance
      ..loadingStyle = EasyLoadingStyle.auto
      ..indicatorType = EasyLoadingIndicatorType.ring
      ..maskType = EasyLoadingMaskType.clear
      ..toastPosition = EasyLoadingToastPosition.bottom
      ..displayDuration = const Duration(seconds: 2)
      ..animationDuration = const Duration(milliseconds: 180);
    const apiClient = RouterOsAutoApiClient();
    _routerViewModel = RouterManagementViewModel(
      widget.routerRepository,
      widget.routerCredentialStore,
      connectionTester: const RouterOsConnectionTester(apiClient),
    );
    _dashboardViewModel = DashboardViewModel(
      widget.routerRepository,
      RouterOsSystemRepository(apiClient, widget.routerCredentialStore),
    );
    _interfacesViewModel = NetworkInterfacesViewModel(
      widget.routerRepository,
      RouterOsInterfaceRepository(apiClient, widget.routerCredentialStore),
    );
    _subscribersViewModel = SubscribersViewModel(
      widget.routerRepository,
      RouterOsSubscriberRepository(apiClient, widget.routerCredentialStore),
    );
    unawaited(_initializeDashboard());
  }

  Future<void> _initializeDashboard() async {
    await _routerViewModel.loadRouters();
    if (!mounted) return;
    await _dashboardViewModel.load();
    if (!mounted) return;
    _lastDashboardRouterSnapshot = List.unmodifiable(
      _routerViewModel.state.routers,
    );
    _routerViewModel.addListener(_handleRouterProfilesChanged);
  }

  void _handleRouterProfilesChanged() {
    final routers = _routerViewModel.state.routers;
    if (listEquals(routers, _lastDashboardRouterSnapshot)) return;
    _lastDashboardRouterSnapshot = List.unmodifiable(routers);
    unawaited(_dashboardViewModel.load());
  }

  @override
  void dispose() {
    _routerViewModel.removeListener(_handleRouterProfilesChanged);
    _routerViewModel.dispose();
    _dashboardViewModel.dispose();
    _interfacesViewModel.dispose();
    _subscribersViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      builder: EasyLoading.init(),
      title: 'MikroTik Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: AppRoutes.dashboard,
      onGenerateRoute: (settings) => AppRouter.onGenerateRoute(
        settings,
        routerViewModel: _routerViewModel,
        dashboardViewModel: _dashboardViewModel,
        interfacesViewModel: _interfacesViewModel,
        subscribersViewModel: _subscribersViewModel,
      ),
    );
  }
}
