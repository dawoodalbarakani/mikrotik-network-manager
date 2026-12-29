// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../../../app/navigation/app_routes.dart';
import '../../../../app/widgets/app_shell.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/router_profile.dart';
import '../view_models/router_management_view_model.dart';

class RouterListPage extends StatelessWidget {
  const RouterListPage({required this.viewModel, super.key});

  final RouterManagementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        final routers = state.routers;
        return AppShell(
          title: l10n.routers,
          currentRoute: AppRoutes.routers,
          actions: [
            IconButton.filledTonal(
              tooltip: l10n.addRouter,
              onPressed: state.isLoading
                  ? null
                  : () => Navigator.pushNamed(context, AppRoutes.addRouter),
              icon: const Icon(Icons.add),
            ),
          ],
          body: LayoutBuilder(
            builder: (context, constraints) {
              final inset = constraints.maxWidth < 600 ? 20.0 : 32.0;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: EdgeInsets.all(inset),
                    child: _buildContent(context, state, routers, l10n),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _testConnection(
    BuildContext context,
    RouterProfile router,
    AppLocalizations l10n,
  ) async {
    await EasyLoading.show(
      status: l10n.testingRouterConnection,
      maskType: EasyLoadingMaskType.clear,
    );
    try {
      final result = await viewModel.testConnection(router);
      await EasyLoading.showSuccess(
        l10n.routerConnectionSucceeded(result.identity, result.version),
      );
    } catch (error) {
      await EasyLoading.showError('${l10n.routerConnectionFailed}: $error');
    }
  }

  Widget _buildContent(
    BuildContext context,
    RouterManagementState state,
    List<RouterProfile> routers,
    AppLocalizations l10n,
  ) {
    if (state.isLoading && routers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.hasError && routers.isEmpty) {
      return _LoadError(onRetry: viewModel.loadRouters);
    }
    if (routers.isEmpty) {
      return _EmptyRouters(
        onAdd: () => Navigator.pushNamed(context, AppRoutes.addRouter),
      );
    }

    return ListView.separated(
      itemCount: routers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final router = routers[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: const CircleAvatar(child: Icon(Icons.router_outlined)),
            title: Text(router.name),
            subtitle: Text(
              '${router.address}:${router.apiPort} · ${router.username}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.connectingRouterId == router.id)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    tooltip: l10n.testRouterConnection,
                    onPressed: state.connectingRouterId != null
                        ? null
                        : () => _testConnection(context, router, l10n),
                    icon: const Icon(Icons.wifi_tethering_outlined),
                  ),
                const SizedBox(width: 8),
                Chip(
                  avatar: Icon(
                    state.connectionResults.containsKey(router.id)
                        ? Icons.verified_outlined
                        : state.failedRouterId == router.id
                        ? Icons.error_outline
                        : Icons.circle_outlined,
                    size: 14,
                  ),
                  label: Text(
                    state.connectionResults.containsKey(router.id)
                        ? l10n.connectionVerified
                        : state.failedRouterId == router.id
                        ? l10n.connectionFailed
                        : l10n.connectionNotVerified,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.storage_outlined, size: 40),
          const SizedBox(height: 16),
          Text(l10n.routerLoadFailed, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _EmptyRouters extends StatelessWidget {
  const _EmptyRouters({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.router_outlined,
                size: 42,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.routersEmptyTitle,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.routersEmptyDescription,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.addRouter),
            ),
          ],
        ),
      ),
    );
  }
}
