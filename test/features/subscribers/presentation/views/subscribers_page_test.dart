// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/features/routers/domain/entities/router_profile.dart';
import 'package:mikrotik_network_manager/features/routers/domain/repositories/router_repository.dart';
import 'package:mikrotik_network_manager/features/subscribers/domain/entities/ppp_subscriber.dart';
import 'package:mikrotik_network_manager/features/subscribers/domain/repositories/subscriber_repository.dart';
import 'package:mikrotik_network_manager/features/subscribers/presentation/view_models/subscribers_view_model.dart';
import 'package:mikrotik_network_manager/features/subscribers/presentation/views/subscribers_page.dart';
import 'package:mikrotik_network_manager/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows live PPP account and filters by username', (tester) async {
    final router = RouterProfile(
      id: 1,
      name: 'Test',
      address: '192.0.2.1',
      apiPort: 8728,
      username: 'admin',
    );
    final viewModel = SubscribersViewModel(_Routers(router), _Subscribers());
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SubscribersPage(viewModel: viewModel)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('alice'), findsOneWidget);
    final sessionAddress = find.textContaining('10.0.0.2').last;
    await tester.ensureVisible(sessionAddress);
    await tester.pumpAndSettle();
    expect(sessionAddress, findsOneWidget);
    await tester.enterText(find.byType(TextField), 'bob');
    await tester.pumpAndSettle();
    expect(find.text('alice'), findsNothing);
    expect(find.textContaining('No subscribers match'), findsOneWidget);
  });

  testWidgets('creates a PPP account and reloads the router snapshot', (
    tester,
  ) async {
    final router = RouterProfile(
      id: 1,
      name: 'Test',
      address: '192.0.2.1',
      apiPort: 8728,
      username: 'admin',
    );
    final repository = _Subscribers();
    final viewModel = SubscribersViewModel(_Routers(router), repository);
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SubscribersPage(viewModel: viewModel)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add PPP account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'bob');
    await tester.enterText(find.byType(TextFormField).at(1), 'new-secret');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.createCount, 1);
    const newAccount = ValueKey('ppp-subscriber-bob');
    final pageList = find
        .descendant(
          of: find.byType(RefreshIndicator),
          matching: find.byType(ListView),
        )
        .first;
    await tester.drag(pageList, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.byKey(newAccount).last, findsOneWidget);
  });
}

class _Routers implements RouterRepository {
  _Routers(this.router);
  final RouterProfile router;
  @override
  Future<List<RouterProfile>> getAll() async => [router];
  @override
  Future<RouterProfile> add(RouterProfile router) => throw UnimplementedError();
  @override
  Future<void> remove(int id) => throw UnimplementedError();
}

class _Subscribers implements SubscriberRepository {
  int createCount = 0;
  List<PppSubscriber> _items = const [
    PppSubscriber(
      id: '*1',
      name: 'alice',
      service: 'pppoe',
      profile: 'home',
      isDisabled: false,
      activeSessions: [
        PppActiveSession(service: 'pppoe', address: '10.0.0.2', uptime: '1h'),
      ],
    ),
  ];

  @override
  Future<List<PppSubscriber>> fetch(RouterProfile router) async =>
      List.unmodifiable(_items);

  @override
  Future<void> create(RouterProfile router, PppSubscriberDraft draft) async {
    createCount++;
    _items = [
      ..._items,
      PppSubscriber(
        id: '*2',
        name: draft.name,
        service: draft.service,
        profile: draft.profile,
        isDisabled: draft.isDisabled,
        activeSessions: const [],
      ),
    ];
  }

  @override
  Future<void> update(
    RouterProfile router,
    String id,
    PppSubscriberDraft draft,
  ) async {}

  @override
  Future<void> setDisabled(
    RouterProfile router,
    String id,
    bool disabled,
  ) async {}

  @override
  Future<void> delete(RouterProfile router, String id) async {}
}
