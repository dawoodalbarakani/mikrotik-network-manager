import 'package:flutter/material.dart';
import '../../features/dashboard/presentation/view_models/dashboard_view_model.dart';
import '../../features/dashboard/presentation/views/dashboard_page.dart';
import '../../features/navigation/presentation/views/feature_placeholder_page.dart';
import '../../l10n/generated/app_localizations.dart';
import 'app_routes.dart';

abstract final class AppRouter {
  static Route<void> onGenerateRoute(
    RouteSettings settings, {
    required DashboardViewModel dashboardViewModel,
  }) {
    final name = settings.name ?? AppRoutes.dashboard;
    final Widget page = switch (name) {
      AppRoutes.dashboard => DashboardPage(viewModel: dashboardViewModel),
      AppRoutes.routers => FeaturePlaceholderPage(
          routeName: name,
          titleBuilder: (l10n) => l10n.routers,
          descriptionBuilder: (l10n) => l10n.routersComingSoon,
          icon: Icons.router_outlined,
        ),
      AppRoutes.subscribers => FeaturePlaceholderPage(
          routeName: name,
          titleBuilder: (l10n) => l10n.subscribers,
          descriptionBuilder: (l10n) => l10n.subscribersComingSoon,
          icon: Icons.people_outline,
        ),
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
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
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
