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
  @override
  Future<List<PppSubscriber>> fetch(RouterProfile router) async => const [
    PppSubscriber(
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
  Future<void> create(RouterProfile router, PppSubscriberDraft draft) async {}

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
