import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/app/app.dart';

void main() {
  testWidgets('shows a truthful not-configured router state', (tester) async {
    await tester.pumpWidget(const MikroTikManagerApp());
    expect(find.text('No router configured'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('primary router action navigates to router route', (tester) async {
    await tester.pumpWidget(const MikroTikManagerApp());
    await tester.tap(find.text('Add router'));
    await tester.pumpAndSettle();
    expect(find.text('Routers'), findsWidgets);
  });
}
