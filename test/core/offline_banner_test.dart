import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/config/locale/app_localizations_setup.dart';
import 'package:maktoob/core/widgets/network/offline_wrapper.dart';

void main() {
  testWidgets('a lost connection that comes back within seconds shows no banner', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizationsSetup.supportedLocales,
        localizationsDelegates: AppLocalizationsSetup.localizationsDelegates,
        home: const OfflineWrapper(child: Scaffold(body: Text('page'))),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    // Nothing is shown before a second check confirms the loss.
    expect(find.byKey(const Key('offline_banner')), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });
}
