import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../../app/navigation/app_routes.dart';
import '../../../../app/widgets/app_shell.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/network_interface.dart';
import '../view_models/network_interfaces_view_model.dart';

class NetworkInterfacesPage extends StatefulWidget {
  const NetworkInterfacesPage({required this.viewModel, super.key});
  final NetworkInterfacesViewModel viewModel;

  @override
  State<NetworkInterfacesPage> createState() => _NetworkInterfacesPageState();
}

class _NetworkInterfacesPageState extends State<NetworkInterfacesPage> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.viewModel.load());
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        return AppShell(
          title: l10n.networkInterfaces,
          currentRoute: AppRoutes.interfaces,
          actions: [
            IconButton(
              tooltip: l10n.refreshInterfaces,
              onPressed: state.selectedRouter == null || state.isRefreshing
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
                final inset = constraints.maxWidth < 600 ? 16.0 : 28.0;
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsetsDirectional.fromSTEB(inset, 24, inset, 36),
                  children: [
                    Text(
                      l10n.interfacesSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (state.routers.length > 1) ...[
                      const SizedBox(height: 16),
                      DropdownMenu<int>(
                        initialSelection: state.selectedRouterId,
                        label: Text(l10n.selectRouter),
                        expandedInsets: EdgeInsets.zero,
                        dropdownMenuEntries: state.routers
                            .where((r) => r.id != null)
                            .map(
                              (r) => DropdownMenuEntry(
                                value: r.id!,
                                label: '${r.name} · ${r.address}',
                              ),
                            )
                            .toList(),
                        onSelected: viewModel.selectRouter,
                      ),
                    ],
                    const SizedBox(height: 18),
                    if (state.isLoading && state.routers.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (state.routers.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l10n.noRouterDashboardDescription),
                        ),
                      )
                    else if (state.isRefreshing && state.interfaces.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (state.errorMessage != null &&
                        state.interfaces.isEmpty)
                      _ErrorPanel(
                        message: state.errorMessage!,
                        retry: viewModel.refresh,
                      )
                    else if (state.interfaces.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l10n.noInterfacesFound),
                        ),
                      )
                    else ...[
                      if (state.errorMessage != null) ...[
                        _ErrorPanel(
                          message: state.errorMessage!,
                          retry: viewModel.refresh,
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.interfacesCount(state.interfaces.length),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          if (state.lastUpdated != null)
                            Text(
                              MaterialLocalizations.of(context).formatTimeOfDay(
                                TimeOfDay.fromDateTime(
                                  state.lastUpdated!.toLocal(),
                                ),
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...state.interfaces.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _InterfaceCard(item: item),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _InterfaceCard extends StatelessWidget {
  const _InterfaceCard({required this.item});
  final NetworkInterface item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final status = item.isDisabled
        ? l10n.disabled
        : item.isRunning
        ? l10n.running
        : l10n.notRunning;
    final color = item.isDisabled
        ? theme.colorScheme.onSurfaceVariant
        : item.isRunning
        ? theme.colorScheme.primary
        : theme.colorScheme.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  child: Icon(
                    _interfaceIcon(item.type),
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: theme.textTheme.titleMedium),
                      Text(
                        item.comment?.isNotEmpty == true
                            ? '${item.type} · ${item.comment}'
                            : item.type,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: theme.textTheme.labelMedium?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 18,
              runSpacing: 10,
              children: [
                _TrafficValue(label: l10n.rx, value: item.rxBitsPerSecond),
                _TrafficValue(label: l10n.tx, value: item.txBitsPerSecond),
                if (item.mtu != null)
                  _DetailValue(label: 'MTU', value: '${item.mtu}'),
                if (item.macAddress != null)
                  _DetailValue(label: 'MAC', value: item.macAddress!),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrafficValue extends StatelessWidget {
  const _TrafficValue({required this.label, required this.value});
  final String label;
  final int? value;
  @override
  Widget build(BuildContext context) => _DetailValue(
    label: label,
    value: value == null
        ? AppLocalizations.of(context)!.notAvailable
        : _formatRate(value!),
  );
}

class _DetailValue extends StatelessWidget {
  const _DetailValue({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelSmall),
      Text(value, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.retry});
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.retry),
            ),
          ),
        ],
      ),
    ),
  );
}

IconData _interfaceIcon(String type) {
  if (type.contains('wireless') || type.contains('wifi')) {
    return Icons.wifi_outlined;
  }
  if (type.contains('vlan')) {
    return Icons.account_tree_outlined;
  }
  if (type.contains('bridge')) {
    return Icons.device_hub_outlined;
  }
  return Icons.cable_outlined;
}

String _formatRate(int bits) {
  const units = ['bps', 'Kbps', 'Mbps', 'Gbps'];
  var value = bits.toDouble();
  var unit = 0;
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  return '${value.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
}
