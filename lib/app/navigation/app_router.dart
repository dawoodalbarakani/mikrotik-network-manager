// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../features/dashboard/presentation/view_models/dashboard_view_model.dart';
import '../../features/dashboard/presentation/views/dashboard_page.dart';
import '../../features/interfaces/presentation/view_models/network_interfaces_view_model.dart';
import '../../features/interfaces/presentation/views/network_interfaces_page.dart';
import '../../features/navigation/presentation/views/feature_placeholder_page.dart';
import '../../features/routers/presentation/view_models/router_management_view_model.dart';
import '../../features/routers/presentation/views/add_router_page.dart';
import '../../features/routers/presentation/views/router_list_page.dart';
import '../../features/subscribers/presentation/view_models/subscribers_view_model.dart';
import '../../features/subscribers/presentation/views/subscribers_page.dart';
import '../../l10n/generated/app_localizations.dart';
import 'app_routes.dart';
import 'app_transitions.dart';

abstract final class AppRouter {
  static Route<void> onGenerateRoute(
    RouteSettings settings, {
    required RouterManagementViewModel routerViewModel,
    required DashboardViewModel dashboardViewModel,
    required NetworkInterfacesViewModel interfacesViewModel,
    required SubscribersViewModel subscribersViewModel,
  }) {
    final name = settings.name ?? AppRoutes.dashboard;
    final Widget page = switch (name) {
      AppRoutes.dashboard => DashboardPage(viewModel: dashboardViewModel),
      AppRoutes.routers => RouterListPage(viewModel: routerViewModel),
      AppRoutes.interfaces => NetworkInterfacesPage(
        viewModel: interfacesViewModel,
      ),
      AppRoutes.addRouter => AddRouterPage(viewModel: routerViewModel),
      AppRoutes.subscribers => SubscribersPage(viewModel: subscribersViewModel),
      AppRoutes.packages => FeaturePlaceholderPage(
        routeName: name,
        titleBuilder: (l10n) => l10n.packages,
        descriptionBuilder: (l10n) => l10n.packagesComingSoon,
        icon: Icons.inventory_2_outlined,
      ),
      AppRoutes.settings => FeaturePlaceholderPage(
        routeName: name,
        titleBuilder: (l10n) => l10n.settings,
        descriptionBuilder: (l10n) => l10n.settingsComingSoon,
        icon: Icons.settings_outlined,
      ),
      _ => const _NotFoundPage(),
    };
    return AppTransitions.fadeThrough(page, settings);
  }
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pageNotFound)),
      body: Center(child: Text(l10n.pageNotFound)),
    );
  }
}
