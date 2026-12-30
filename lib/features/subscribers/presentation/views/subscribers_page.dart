import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../../app/navigation/app_routes.dart';
import '../../../../app/widgets/app_shell.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/ppp_subscriber.dart';
import '../view_models/subscribers_view_model.dart';

class SubscribersPage extends StatefulWidget {
  const SubscribersPage({required this.viewModel, super.key});

  final SubscribersViewModel viewModel;

  @override
  State<SubscribersPage> createState() => _SubscribersPageState();
}

class _SubscribersPageState extends State<SubscribersPage> {
  final _searchController = TextEditingController();
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    unawaited(widget.viewModel.load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _runMutation(
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
    }
  }

  Future<void> _addSubscriber(AppLocalizations l10n) async {
    final draft = await _showSubscriberEditor(context, l10n);
    if (draft == null) return;
    await _runMutation(
      () => widget.viewModel.create(draft),
      l10n.subscriberCreated,
    );
  }

  Future<void> _editSubscriber(
    PppSubscriber subscriber,
    AppLocalizations l10n,
  ) async {
    final id = subscriber.id;
    if (id == null) return;
    final draft = await _showSubscriberEditor(
      context,
      l10n,
      subscriber: subscriber,
    );
    if (draft == null) return;
    await _runMutation(
      () => widget.viewModel.update(id, draft),
      l10n.subscriberUpdated,
    );
  }

  Future<void> _deleteSubscriber(
    PppSubscriber subscriber,
    AppLocalizations l10n,
  ) async {
    final id = subscriber.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteSubscriber),
        content: Text(l10n.confirmDeleteSubscriber(subscriber.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteSubscriber),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _runMutation(
      () => widget.viewModel.delete(id),
      l10n.subscriberDeleted,
    );
  }

  Future<void> _handleSubscriberAction(
    _SubscriberAction action,
    PppSubscriber subscriber,
    AppLocalizations l10n,
  ) async {
    switch (action) {
      case _SubscriberAction.edit:
        await _editSubscriber(subscriber, l10n);
      case _SubscriberAction.toggle:
        final id = subscriber.id;
        if (id == null) return;
        await _runMutation(
          () => widget.viewModel.setDisabled(id, !subscriber.isDisabled),
          l10n.subscriberStatusUpdated,
        );
      case _SubscriberAction.delete:
        await _deleteSubscriber(subscriber, l10n);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        final query = _searchController.text.trim().toLowerCase();
        final visible = state.subscribers.where((subscriber) {
          final matchesQuery =
              query.isEmpty ||
              subscriber.name.toLowerCase().contains(query) ||
              (subscriber.comment?.toLowerCase().contains(query) ?? false) ||
              (subscriber.profile?.toLowerCase().contains(query) ?? false);
          final matchesFilter = switch (_filter) {
            'active' => subscriber.isActive,
            'disabled' => subscriber.isDisabled,
            _ => true,
          };
          return matchesQuery && matchesFilter;
        }).toList();

        return AppShell(
          title: l10n.subscribers,
          currentRoute: AppRoutes.subscribers,
          actions: [
            IconButton(
              tooltip: l10n.refreshSubscribers,
              onPressed: state.selectedRouter == null || state.isRefreshing
                  ? null
                  : widget.viewModel.refresh,
              icon: state.isRefreshing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
          body: RefreshIndicator(
            onRefresh: widget.viewModel.refresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final inset = constraints.maxWidth < 600 ? 16.0 : 28.0;
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsetsDirectional.fromSTEB(inset, 20, inset, 36),
                  children: [
                    Text(
                      l10n.subscribersSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FilledButton.icon(
                        onPressed:
                            state.selectedRouter == null || state.isRefreshing
                            ? null
                            : () => _addSubscriber(l10n),
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        label: Text(l10n.addSubscriber),
                      ),
                    ),
                    if (state.routers.length > 1) ...[
                      const SizedBox(height: 16),
                      DropdownMenu<int>(
                        initialSelection: state.selectedRouterId,
                        label: Text(l10n.selectRouter),
                        expandedInsets: EdgeInsets.zero,
                        dropdownMenuEntries: state.routers
                            .where((router) => router.id != null)
                            .map(
                              (router) => DropdownMenuEntry(
                                value: router.id!,
                                label: '${router.name} · ${router.address}',
                              ),
                            )
                            .toList(),
                        onSelected: widget.viewModel.selectRouter,
                      ),
                    ],
                    const SizedBox(height: 16),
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
                    else if (state.isRefreshing && state.subscribers.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (state.errorMessage != null &&
                        state.subscribers.isEmpty)
                      _ErrorPanel(
                        message: state.errorMessage!,
                        retry: widget.viewModel.refresh,
                      )
                    else ...[
                      _SummaryRow(
                        total: state.subscribers.length,
                        active: state.activeSessionCount,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: l10n.searchSubscribers,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: l10n.clearSearch,
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(value: 'all', label: Text(l10n.all)),
                          ButtonSegment(
                            value: 'active',
                            label: Text(l10n.active),
                          ),
                          ButtonSegment(
                            value: 'disabled',
                            label: Text(l10n.disabled),
                          ),
                        ],
                        selected: {_filter},
                        onSelectionChanged: (values) =>
                            setState(() => _filter = values.first),
                      ),
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        _ErrorPanel(
                          message: state.errorMessage!,
                          retry: widget.viewModel.refresh,
                        ),
                      ],
                      const SizedBox(height: 12),
                      if (visible.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(child: Text(l10n.noSubscribersMatch)),
                          ),
                        )
                      else
                        ...visible.map(
                          (subscriber) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _SubscriberCard(
                              subscriber: subscriber,
                              enabled: !state.isRefreshing,
                              onAction: (action) => _handleSubscriberAction(
                                action,
                                subscriber,
                                l10n,
                              ),
                            ),
                          ),
                        ),
                      if (state.lastUpdated != null)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            l10n.lastUpdated(
                              MaterialLocalizations.of(context).formatTimeOfDay(
                                TimeOfDay.fromDateTime(
                                  state.lastUpdated!.toLocal(),
                                ),
                              ),
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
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

enum _SubscriberAction { edit, toggle, delete }

Future<PppSubscriberDraft?> _showSubscriberEditor(
  BuildContext context,
  AppLocalizations l10n, {
  PppSubscriber? subscriber,
}) => showDialog<PppSubscriberDraft>(
  context: context,
  builder: (context) =>
      _SubscriberEditorDialog(l10n: l10n, subscriber: subscriber),
);

class _SubscriberEditorDialog extends StatefulWidget {
  const _SubscriberEditorDialog({required this.l10n, this.subscriber});

  final AppLocalizations l10n;
  final PppSubscriber? subscriber;

  @override
  State<_SubscriberEditorDialog> createState() =>
      _SubscriberEditorDialogState();
}

class _SubscriberEditorDialogState extends State<_SubscriberEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _username;
  late final TextEditingController _password;
  late final TextEditingController _profile;
  late final TextEditingController _comment;
  late final TextEditingController _callerId;
  late final TextEditingController _remoteAddress;
  late final TextEditingController _localAddress;
  late String _service;

  @override
  void initState() {
    super.initState();
    final subscriber = widget.subscriber;
    _username = TextEditingController(text: subscriber?.name ?? '');
    _password = TextEditingController();
    _profile = TextEditingController(text: subscriber?.profile ?? '');
    _comment = TextEditingController(text: subscriber?.comment ?? '');
    _callerId = TextEditingController(text: subscriber?.callerId ?? '');
    _remoteAddress = TextEditingController(
      text: subscriber?.remoteAddress ?? '',
    );
    _localAddress = TextEditingController(text: subscriber?.localAddress ?? '');
    _service = subscriber?.service ?? 'pppoe';
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _profile.dispose();
    _comment.dispose();
    _callerId.dispose();
    _remoteAddress.dispose();
    _localAddress.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final subscriber = widget.subscriber;
    Navigator.pop(
      context,
      PppSubscriberDraft(
        name: _username.text.trim(),
        service: _service,
        password: _password.text.isEmpty ? null : _password.text,
        profile: _profile.text,
        comment: _comment.text,
        callerId: _callerId.text,
        remoteAddress: _remoteAddress.text,
        localAddress: _localAddress.text,
        isDisabled: subscriber?.isDisabled ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(
        widget.subscriber == null ? l10n.addSubscriber : l10n.editSubscriber,
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _username,
                  decoration: InputDecoration(
                    labelText: l10n.subscriberUsername,
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.fieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.subscriberPassword,
                    helperText: l10n.subscriberPasswordHint,
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      widget.subscriber == null &&
                          (value == null || value.isEmpty)
                      ? l10n.fieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _service,
                  decoration: InputDecoration(
                    labelText: l10n.subscriberService,
                  ),
                  items:
                      const [
                            'pppoe',
                            'any',
                            'pptp',
                            'l2tp',
                            'sstp',
                            'ovpn',
                            'async',
                          ]
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value.toUpperCase()),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _service = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                _EditorField(
                  controller: _profile,
                  label: l10n.subscriberProfile,
                ),
                _EditorField(
                  controller: _comment,
                  label: l10n.subscriberComment,
                ),
                _EditorField(
                  controller: _callerId,
                  label: l10n.subscriberCallerId,
                ),
                _EditorField(
                  controller: _remoteAddress,
                  label: l10n.subscriberRemoteAddress,
                ),
                _EditorField(
                  controller: _localAddress,
                  label: l10n.subscriberLocalAddress,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}

class _EditorField extends StatelessWidget {
  const _EditorField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      textInputAction: TextInputAction.next,
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.total, required this.active});
  final int total;
  final int active;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            label: l10n.totalSubscribers,
            value: '$total',
            icon: Icons.people_outline,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryTile(
            label: l10n.activeSessions,
            value: '$active',
            icon: Icons.wifi_tethering_rounded,
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: Theme.of(context).textTheme.titleLarge),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SubscriberCard extends StatelessWidget {
  const _SubscriberCard({
    required this.subscriber,
    required this.enabled,
    required this.onAction,
  });

  final PppSubscriber subscriber;
  final bool enabled;
  final ValueChanged<_SubscriberAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final status = subscriber.isDisabled
        ? l10n.disabled
        : subscriber.isActive
        ? l10n.active
        : l10n.inactive;
    final color = subscriber.isDisabled
        ? theme.colorScheme.onSurfaceVariant
        : subscriber.isActive
        ? theme.colorScheme.primary
        : theme.colorScheme.tertiary;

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
                    Icons.person_outline,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscriber.name,
                        key: ValueKey('ppp-subscriber-${subscriber.name}'),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        [
                          subscriber.service,
                          if (subscriber.profile != null) subscriber.profile!,
                        ].join(' · '),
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
                PopupMenuButton<_SubscriberAction>(
                  enabled: enabled && subscriber.id != null,
                  tooltip: l10n.editSubscriber,
                  onSelected: onAction,
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _SubscriberAction.edit,
                      child: Text(l10n.editSubscriber),
                    ),
                    PopupMenuItem(
                      value: _SubscriberAction.toggle,
                      child: Text(
                        subscriber.isDisabled
                            ? l10n.enableSubscriber
                            : l10n.disableSubscriber,
                      ),
                    ),
                    PopupMenuItem(
                      value: _SubscriberAction.delete,
                      child: Text(l10n.deleteSubscriber),
                    ),
                  ],
                ),
              ],
            ),
            if (subscriber.comment?.isNotEmpty == true) ...[
              const SizedBox(height: 10),
              Text(subscriber.comment!, style: theme.textTheme.bodyMedium),
            ],
            if (subscriber.activeSessions.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 10),
              for (final session in subscriber.activeSessions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      if (session.address != null)
                        _SessionDetail(
                          label: l10n.ipAddress,
                          value: session.address!,
                        ),
                      if (session.uptime != null)
                        _SessionDetail(
                          label: l10n.uptime,
                          value: session.uptime!,
                        ),
                      if (session.callerId != null)
                        _SessionDetail(
                          label: l10n.callerId,
                          value: session.callerId!,
                        ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SessionDetail extends StatelessWidget {
  const _SessionDetail({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) =>
      Text('$label: $value', style: Theme.of(context).textTheme.bodySmall);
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
