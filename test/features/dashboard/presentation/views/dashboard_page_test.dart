import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/app/app.dart';

void main() {
  testWidgets('shows a truthful not-configured router state', (tester) async {
    await tester.pumpWidget(const MikroTikManagerApp());
    expect(find.text('لم تتم إضافة راوتر'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('primary router action navigates to router route', (tester) async {
    await tester.pumpWidget(const MikroTikManagerApp());
    await tester.tap(find.text('إضافة راوتر'));
    await tester.pumpAndSettle();
    expect(find.text('أجهزة الراوتر'), findsWidgets);
  });
}
