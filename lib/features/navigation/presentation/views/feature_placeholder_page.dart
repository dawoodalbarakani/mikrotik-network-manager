// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../../../app/navigation/app_routes.dart';
import '../../../../l10n/generated/app_localizations.dart';

typedef LocalizedTextBuilder = String Function(AppLocalizations l10n);

class FeaturePlaceholderPage extends StatelessWidget {
  const FeaturePlaceholderPage({
    required this.routeName,
    required this.titleBuilder,
    required this.descriptionBuilder,
    required this.icon,
    super.key,
  });
  final String routeName;
  final LocalizedTextBuilder titleBuilder;
  final LocalizedTextBuilder descriptionBuilder;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const routes = [
      AppRoutes.dashboard,
      AppRoutes.routers,
      AppRoutes.interfaces,
      AppRoutes.subscribers,
      AppRoutes.packages,
    ];
    final labels = [
      l10n.dashboard,
      l10n.routers,
      l10n.networkInterfaces,
      l10n.subscribers,
      l10n.packages,
    ];
    const icons = [
      Icons.dashboard_outlined,
      Icons.router_outlined,
      Icons.cable_outlined,
      Icons.people_outline,
      Icons.inventory_2_outlined,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titleBuilder(l10n))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  titleBuilder(l10n),
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(descriptionBuilder(l10n), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: routes.indexOf(routeName).clamp(0, routes.length - 1),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          if (routes[index] != routeName) {
            Navigator.pushReplacementNamed(context, routes[index]);
          }
        },
        destinations: List.generate(
          routes.length,
          (index) => NavigationDestination(
            icon: Icon(icons[index]),
            label: labels[index],
          ),
        ),
      ),
    );
  }
}
