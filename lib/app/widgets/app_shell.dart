// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../navigation/app_routes.dart';
import '../../l10n/generated/app_localizations.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    required this.title,
    required this.currentRoute,
    required this.body,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String currentRoute;
  final Widget body;
  final List<Widget> actions;

  static const _routes = [
    AppRoutes.dashboard,
    AppRoutes.routers,
    AppRoutes.interfaces,
    AppRoutes.subscribers,
    AppRoutes.packages,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 840;
    final selectedIndex = _routes.indexOf(currentRoute).clamp(0, 4);
    final destinations = [
      _Destination(Icons.dashboard_outlined, l10n.dashboard),
      _Destination(Icons.router_outlined, l10n.routers),
      _Destination(Icons.cable_outlined, l10n.networkInterfaces),
      _Destination(Icons.people_outline, l10n.subscribers),
      _Destination(Icons.inventory_2_outlined, l10n.packages),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          ...actions,
          if (currentRoute != AppRoutes.settings)
            IconButton(
              tooltip: l10n.settings,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
              icon: const Icon(Icons.settings_outlined),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide) ...[
              NavigationRail(
                selectedIndex: selectedIndex,
                labelType: NavigationRailLabelType.all,
                groupAlignment: -0.8,
                onDestinationSelected: (index) {
                  if (_routes[index] != currentRoute) {
                    Navigator.pushReplacementNamed(context, _routes[index]);
                  }
                },
                destinations: destinations
                    .map(
                      (item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.icon, fill: 1),
                        label: Text(item.label),
                      ),
                    )
                    .toList(),
              ),
              const VerticalDivider(width: 1, thickness: 1),
            ],
            Expanded(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: KeyedSubtree(key: ValueKey(currentRoute), child: body),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                if (_routes[index] != currentRoute) {
                  Navigator.pushReplacementNamed(context, _routes[index]);
                }
              },
              destinations: destinations
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item.icon),
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _Destination {
  const _Destination(this.icon, this.label);
  final IconData icon;
  final String label;
}
