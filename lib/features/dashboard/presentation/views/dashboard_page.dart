import 'package:flutter/material.dart';

import '../../../../app/navigation/app_routes.dart';
import '../../../../app/widgets/app_shell.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../routers/presentation/view_models/router_management_view_model.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({required this.routerViewModel, super.key});

  final RouterManagementViewModel routerViewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: routerViewModel,
      builder: (context, _) {
        final routerCount = routerViewModel.state.routers.length;
        return AppShell(
          title: l10n.appTitle,
          currentRoute: AppRoutes.dashboard,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final inset = constraints.maxWidth < 600 ? 20.0 : 32.0;
              return SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(inset, 28, inset, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.welcomeTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.welcomeSubtitle,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 28),
                        _RouterOnboardingCard(routerCount: routerCount),
                        const SizedBox(height: 18),
                        Card(
                          child: ListTile(
                            minVerticalPadding: 18,
                            leading: Icon(
                              Icons.cable_outlined,
                              color: theme.colorScheme.primary,
                            ),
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
        );
      },
    );
  }
}

class _RouterOnboardingCard extends StatelessWidget {
  const _RouterOnboardingCard({required this.routerCount});

  final int routerCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasRouters = routerCount > 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.router_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hasRouters
                        ? l10n.routerProfilesAdded(routerCount)
                        : l10n.routerNotConfigured,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Icon(
                  hasRouters
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              hasRouters
                  ? l10n.routerProfilesAddedDescription
                  : l10n.routerNotConfiguredDescription,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.routers),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.manageRouters),
            ),
          ],
        ),
      ),
    );
  }
}
