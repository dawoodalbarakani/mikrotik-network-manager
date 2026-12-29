// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mikrotik_network_manager/l10n/generated/app_localizations.dart';

void main() {
  test('supports Arabic and English', () {
    expect(
      AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
      containsAll(['ar', 'en']),
    );
  });

  testWidgets('resolves the Arabic app title and RTL direction', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _Title(),
      ),
    );
    expect(find.text('مدير MikroTik'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('مدير MikroTik'))),
      TextDirection.rtl,
    );
  });

  testWidgets('resolves the English app title and LTR direction', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _Title(),
      ),
    );
    expect(find.text('MikroTik Manager'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('MikroTik Manager'))),
      TextDirection.ltr,
    );
  });
}

class _Title extends StatelessWidget {
  const _Title();
  @override
  Widget build(BuildContext context) =>
      Text(AppLocalizations.of(context)!.appTitle);
}
