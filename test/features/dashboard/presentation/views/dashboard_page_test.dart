// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/app/app.dart';

import '../../../../helpers/fake_router_credential_store.dart';
import '../../../../helpers/fake_router_repository.dart';

void main() {
  testWidgets('shows a truthful not-configured router state', (tester) async {
    await tester.pumpWidget(
      MikroTikManagerApp(
        routerRepository: FakeRouterRepository(),
        routerCredentialStore: FakeRouterCredentialStore(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No router configured'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('dashboard opens the router inventory', (tester) async {
    await tester.pumpWidget(
      MikroTikManagerApp(
        routerRepository: FakeRouterRepository(),
        routerCredentialStore: FakeRouterCredentialStore(),
      ),
    );
    await tester.tap(find.text('Manage routers'));
    await tester.pumpAndSettle();

    expect(find.text('Your routers'), findsOneWidget);
  });

  testWidgets('router inventory opens the add-router form', (tester) async {
    await tester.pumpWidget(
      MikroTikManagerApp(
        routerRepository: FakeRouterRepository(),
        routerCredentialStore: FakeRouterCredentialStore(),
      ),
    );
    await tester.tap(find.text('Manage routers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add router'));
    await tester.pumpAndSettle();

    expect(find.text('Router details'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));
  });

  testWidgets('saving a router persists it in the visible inventory', (
    tester,
  ) async {
    await tester.pumpWidget(
      MikroTikManagerApp(
        routerRepository: FakeRouterRepository(),
        routerCredentialStore: FakeRouterCredentialStore(),
      ),
    );
    await tester.tap(find.text('Manage routers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add router'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Office');
    await tester.enterText(fields.at(1), '192.168.88.1');
    await tester.enterText(fields.at(2), '8728');
    await tester.enterText(fields.at(3), 'admin');
    await tester.enterText(fields.at(4), 'router-secret');
    final saveButton = find.text('Save router profile');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Office'), findsOneWidget);
    expect(find.text('Not tested'), findsOneWidget);
  });

  testWidgets('uses a navigation rail on wide layouts', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MikroTikManagerApp(
        routerRepository: FakeRouterRepository(),
        routerCredentialStore: FakeRouterCredentialStore(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
