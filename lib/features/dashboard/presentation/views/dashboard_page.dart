import 'package:flutter/material.dart';
import '../../../../app/navigation/app_routes.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../view_models/dashboard_view_model.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({required this.viewModel, super.key});
  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inset = constraints.maxWidth < 600 ? 20.0 : 32.0;
            return SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(inset, 24, inset, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.welcomeTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          )),
                      const SizedBox(height: 8),
                      Text(l10n.welcomeSubtitle,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          )),
                      const SizedBox(height: 28),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.router_outlined,
                                    color: theme.colorScheme.primary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(l10n.routerNotConfigured,
                                      style: theme.textTheme.titleLarge),
                                ),
                                Icon(Icons.info_outline,
                                    color: theme.colorScheme.onSurfaceVariant),
                              ]),
                              const SizedBox(height: 12),
                              Text(l10n.routerNotConfiguredDescription),
                              const SizedBox(height: 20),
                              FilledButton.icon(
                                onPressed: () => Navigator.pushNamed(
                                    context, AppRoutes.routers),
                                icon: const Icon(Icons.add),
                                label: Text(l10n.addRouter),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: ListTile(
                          leading: Icon(Icons.cable_outlined,
                              color: theme.colorScheme.primary),
                          title: Text(l10n.connectionMode),
                          subtitle: Text(l10n.connectionModeDescription),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          const routes = [
            AppRoutes.dashboard,
            AppRoutes.routers,
            AppRoutes.subscribers,
            AppRoutes.packages,
          ];
          if (index != 0) {
            Navigator.pushReplacementNamed(context, routes[index]);
          }
        },
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              label: l10n.dashboard),
          NavigationDestination(
              icon: const Icon(Icons.router_outlined), label: l10n.routers),
          NavigationDestination(
              icon: const Icon(Icons.people_outline), label: l10n.subscribers),
          NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              label: l10n.packages),
        ],
      ),
    );
  }
}
