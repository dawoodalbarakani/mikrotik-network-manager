// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../domain/entities/router_system_metrics.dart';
import '../../../../app/navigation/app_routes.dart';
import '../../../../app/widgets/app_shell.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../view_models/dashboard_view_model.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        return AppShell(
          title: l10n.dashboard,
          currentRoute: AppRoutes.dashboard,
          actions: [
            IconButton(
              tooltip: l10n.refreshMetrics,
              onPressed: state.isRefreshing || state.selectedRouter == null
                  ? null
                  : viewModel.refresh,
              icon: state.isRefreshing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
          body: RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final inset = constraints.maxWidth < 600 ? 20.0 : 32.0;
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsetsDirectional.fromSTEB(inset, 24, inset, 36),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DashboardHeader(viewModel: viewModel),
                          const SizedBox(height: 20),
                          if (state.isLoading && state.routers.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (state.routers.isEmpty)
                            _NoRouterCard()
                          else ...[
                            if (state.errorMessage != null) ...[
                              _ErrorCard(message: state.errorMessage!),
                              const SizedBox(height: 16),
                            ],
                            if (state.metrics == null && state.isRefreshing)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 48),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (state.metrics == null)
                              _UnavailableCard(onRetry: viewModel.refresh)
                            else
                              _LiveMetrics(
                                metrics: state.metrics!,
                                state: state,
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = viewModel.state;
    final selected = state.selectedRouter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.liveSystemOverview,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          selected == null
              ? l10n.welcomeSubtitle
              : '${selected.name}  ·  ${selected.address}',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (state.isRefreshing) ...[
          const SizedBox(height: 14),
          const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 8),
          Text(l10n.refreshingMetrics, style: theme.textTheme.bodySmall),
        ],
        if (state.routers.length > 1) ...[
          const SizedBox(height: 18),
          DropdownMenu<int>(
            initialSelection: state.selectedRouterId,
            label: Text(l10n.selectRouter),
            leadingIcon: const Icon(Icons.router_outlined),
            expandedInsets: EdgeInsets.zero,
            dropdownMenuEntries: state.routers
                .where((router) => router.id != null)
                .map(
                  (router) => DropdownMenuEntry<int>(
                    value: router.id!,
                    label: '${router.name} · ${router.address}',
                  ),
                )
                .toList(),
            onSelected: viewModel.selectRouter,
          ),
        ],
      ],
    );
  }
}

class _LiveMetrics extends StatelessWidget {
  const _LiveMetrics({required this.metrics, required this.state});

  final RouterSystemMetrics metrics;
  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final time = state.lastUpdated;
    final formattedTime = time == null
        ? l10n.notAvailable
        : MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(TimeOfDay.fromDateTime(time.toLocal()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.systemInformation, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: const Icon(Icons.router_outlined),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(metrics.identity, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        'RouterOS ${metrics.version}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.check_circle_outline,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            const spacing = 14.0;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: width,
                  child: _ProgressMetricCard(
                    title: l10n.cpuLoad,
                    value: metrics.cpuLoadPercent == null
                        ? l10n.notAvailable
                        : '${metrics.cpuLoadPercent}%',
                    progress: metrics.cpuLoadPercent == null
                        ? null
                        : metrics.cpuLoadPercent! / 100,
                    icon: Icons.memory_outlined,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _ProgressMetricCard(
                    title: l10n.memoryUsage,
                    value: metrics.memoryUsage == null
                        ? l10n.notAvailable
                        : '${(metrics.memoryUsage! * 100).round()}%',
                    progress: metrics.memoryUsage,
                    icon: Icons.storage_outlined,
                    detail:
                        metrics.freeMemoryBytes == null ||
                            metrics.totalMemoryBytes == null
                        ? null
                        : '${l10n.freeMemory}: ${_formatBytes(metrics.freeMemoryBytes!)} · ${l10n.totalMemory}: ${_formatBytes(metrics.totalMemoryBytes!)}',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _InfoMetricCard(
                    title: l10n.uptime,
                    value: metrics.uptime,
                    icon: Icons.schedule_outlined,
                    detail: metrics.platform ?? metrics.boardName,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _InfoMetricCard(
                    title: l10n.routerBoard,
                    value: metrics.boardName ?? l10n.notAvailable,
                    icon: Icons.developer_board_outlined,
                    detail: metrics.platform,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _InfoMetricCard(
                    title: l10n.cpuDetails,
                    value: metrics.cpuCount == null
                        ? l10n.notAvailable
                        : '${metrics.cpuCount} × ${metrics.cpuFrequencyMhz == null ? l10n.notAvailable : '${metrics.cpuFrequencyMhz} MHz'}',
                    icon: Icons.speed_outlined,
                    detail: metrics.cpuFrequencyMhz == null
                        ? null
                        : '${metrics.cpuFrequencyMhz} MHz',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _InfoMetricCard(
                    title: l10n.hardwarePlatform,
                    value: metrics.platform ?? l10n.notAvailable,
                    icon: Icons.devices_other_outlined,
                    detail: 'RouterOS ${metrics.version}',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            l10n.lastUpdated(formattedTime),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressMetricCard extends StatelessWidget {
  const _ProgressMetricCard({
    required this.title,
    required this.value,
    required this.progress,
    required this.icon,
    this.detail,
  });

  final String title;
  final String value;
  final double? progress;
  final IconData icon;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            if (progress == null)
              const SizedBox(height: 4)
            else
              LinearProgressIndicator(value: progress),
            if (detail != null) ...[
              const SizedBox(height: 12),
              Text(detail!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoMetricCard extends StatelessWidget {
  const _InfoMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    this.detail,
  });

  final String title;
  final String value;
  final IconData icon;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: 10),
              Text(
                detail!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoRouterCard extends StatelessWidget {
  const _NoRouterCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.router_outlined,
              size: 32,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noRouterDashboardTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(l10n.noRouterDashboardDescription),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.addRouter),
              icon: const Icon(Icons.add),
              label: Text(l10n.addRouter),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableCard extends StatelessWidget {
  const _UnavailableCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.liveMetricsUnavailable),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatBytes(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
}
