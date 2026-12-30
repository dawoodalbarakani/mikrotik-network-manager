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

  Future<void> _createSubscriber() async {
    final draft = await _showEditor();
    if (draft == null || !mounted) return;
    try {
      await widget.viewModel.create(draft);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _editSubscriber(PppSubscriber subscriber) async {
    final draft = await _showEditor(subscriber);
    if (draft == null || !mounted) return;
    final id = subscriber.id;
    if (id == null || id.isEmpty) {
      _showError(StateError('RouterOS did not provide a secret identifier.'));
      return;
    }
    try {
      await widget.viewModel.update(id, draft);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _toggleSubscriber(PppSubscriber subscriber) async {
    final id = subscriber.id;
    if (id == null || id.isEmpty) {
      _showError(StateError('RouterOS did not provide a secret identifier.'));
      return;
    }
    try {
      await widget.viewModel.setDisabled(id, !subscriber.isDisabled);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _deleteSubscriber(PppSubscriber subscriber) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_localized(context, 'حذف حساب PPP؟', 'Delete PPP account?')),
        content: Text(
          _localized(
            context,
            'سيتم حذف الحساب ${subscriber.name} من الراوتر. لا يمكن التراجع عن هذه العملية.',
            'The account ${subscriber.name} will be removed from the router. This cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_localized(context, 'إلغاء', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_localized(context, 'حذف', 'Delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final id = subscriber.id;
    if (id == null || id.isEmpty) {
      _showError(StateError('RouterOS did not provide a secret identifier.'));
      return;
    }
    try {
      await widget.viewModel.delete(id);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<PppSubscriberDraft?> _showEditor([
    PppSubscriber? subscriber,
  ]) async {
    final name = TextEditingController(text: subscriber?.name ?? '');
    final password = TextEditingController();
    final profile = TextEditingController(text: subscriber?.profile ?? '');
    final comment = TextEditingController(text: subscriber?.comment ?? '');
    final callerId = TextEditingController(text: subscriber?.callerId ?? '');
    final remoteAddress = TextEditingController(
      text: subscriber?.remoteAddress ?? '',
    );
    final localAddress = TextEditingController(
      text: subscriber?.localAddress ?? '',
    );
    const services = ['any', 'pppoe', 'pptp', 'l2tp', 'sstp', 'ovpn', 'async'];
    var service = services.contains(subscriber?.service)
        ? subscriber!.service
        : 'pppoe';
    var disabled = subscriber?.isDisabled ?? false;
    try {
      return await showDialog<PppSubscriberDraft>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              _localized(
                context,
                subscriber == null ? 'إضافة مشترك' : 'تعديل المشترك',
                subscriber == null ? 'Add subscriber' : 'Edit subscriber',
              ),
            ),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: _localized(context, 'اسم المستخدم', 'Username'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: password,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: _localized(
                          context,
                          subscriber == null
                              ? 'كلمة المرور'
                              : 'كلمة مرور جديدة (اختياري)',
                          subscriber == null
                              ? 'Password'
                              : 'New password (optional)',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: service,
                      decoration: InputDecoration(
                        labelText: _localized(context, 'الخدمة', 'Service'),
                      ),
                      items: [
                        for (final item in services)
                          DropdownMenuItem(value: item, child: Text(item)),
                      ],
                      onChanged: (value) {
                        if (value != null) setDialogState(() => service = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: profile,
                      decoration: InputDecoration(
                        labelText: _localized(context, 'الملف الشخصي', 'Profile'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: comment,
                      decoration: InputDecoration(
                        labelText: _localized(context, 'ملاحظات', 'Comment'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: callerId,
                      decoration: const InputDecoration(labelText: 'Caller ID'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: localAddress,
                      decoration: InputDecoration(
                        labelText: _localized(context, 'العنوان المحلي', 'Local address'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: remoteAddress,
                      decoration: InputDecoration(
                        labelText: _localized(context, 'العنوان البعيد', 'Remote address'),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: disabled,
                      title: Text(_localized(context, 'معطّل', 'Disabled')),
                      onChanged: (value) =>
                          setDialogState(() => disabled = value),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(_localized(context, 'إلغاء', 'Cancel')),
              ),
              FilledButton(
                onPressed: () {
                  if (name.text.trim().isEmpty ||
                      (subscriber == null && password.text.isEmpty)) {
                    return;
                  }
                  Navigator.pop(
                    dialogContext,
                    PppSubscriberDraft(
                      name: name.text,
                      service: service,
                      password: password.text.isEmpty ? null : password.text,
                      profile: profile.text,
                      comment: comment.text,
                      callerId: callerId.text,
                      localAddress: localAddress.text,
                      remoteAddress: remoteAddress.text,
                      isDisabled: disabled,
                    ),
                  );
                },
                child: Text(_localized(context, 'حفظ', 'Save')),
              ),
            ],
          ),
        ),
      );
    } finally {
      name.dispose();
      password.dispose();
      profile.dispose();
      comment.dispose();
      callerId.dispose();
      localAddress.dispose();
      remoteAddress.dispose();
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString())),
    );
  }

  String _localized(BuildContext context, String arabic, String english) =>
      Localizations.localeOf(context).languageCode == 'ar' ? arabic : english;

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
              tooltip: _localized(context, 'إضافة مشترك', 'Add subscriber'),
              onPressed: state.isRefreshing ? null : _createSubscriber,
              icon: const Icon(Icons.person_add_alt_1_rounded),
            ),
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
                              onEdit: () => _editSubscriber(subscriber),
                              onToggleDisabled: () => _toggleSubscriber(subscriber),
                              onDelete: () => _deleteSubscriber(subscriber),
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
    required this.onEdit,
    required this.onToggleDisabled,
    required this.onDelete,
  });

  final PppSubscriber subscriber;
  final VoidCallback onEdit;
  final VoidCallback onToggleDisabled;
  final VoidCallback onDelete;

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
                      Text(subscriber.name, style: theme.textTheme.titleMedium),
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
                PopupMenuButton<String>(
                  tooltip: _localized(context, 'إجراءات الحساب', 'Account actions'),
                  onSelected: (action) {
                    switch (action) {
                      case 'edit':
                        onEdit();
                        break;
                      case 'toggle':
                        onToggleDisabled();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(_localized(context, 'تعديل', 'Edit')),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        subscriber.isDisabled
                            ? _localized(context, 'تفعيل', 'Enable')
                            : _localized(context, 'تعطيل', 'Disable'),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(_localized(context, 'حذف', 'Delete')),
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
