import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/config/locale/app_localizations_setup.dart';
import 'package:maktoob/features/events/domain/entities/event_entity.dart';
import 'package:maktoob/features/events/domain/entities/event_page.dart';
import 'package:maktoob/features/events/presentation/widgets/my_events_filters.dart';

void main() {
  testWidgets('on a wide screen the status chips sit side by side, each as wide as its words', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizationsSetup.supportedLocales,
        localizationsDelegates: AppLocalizationsSetup.localizationsDelegates,
        home: Scaffold(
          body: MyEventsFilters(
            wrap: true,
            selected: null,
            counts: const EventCounts(all: 3, byStatus: {EventStatus.draft: 1}),
            onSelect: (_) {},
          ),
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();

    final chips = find.descendant(of: find.byType(Wrap), matching: find.byType(Semantics));
    expect(chips, findsWidgets);
    final first = tester.getRect(chips.first);
    expect(first.width, lessThan(300), reason: 'a chip must not take the whole row');
    // The second chip is on the same line as the first.
    expect(tester.getRect(chips.at(1)).top, first.top);
  });
}
