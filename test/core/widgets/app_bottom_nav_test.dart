import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/widgets/app_bottom_nav.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows the selected item and reports taps', (tester) async {
    NavTab? tapped;
    await pumpTestApp(
      tester,
      AppBottomNav(selected: NavTab.home, onTap: (tab) => tapped = tab),
    );

    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
    // No buttons for screens that do not exist yet
    expect(find.byType(IconButton), findsNWidgets(4));

    await tester.tap(find.byTooltip('Saved'));
    expect(tapped, NavTab.saved);
    await tester.tap(find.byTooltip('Bookings'));
    expect(tapped, NavTab.bookings);
  });

  testWidgets('Khmer labels, narrow screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpTestApp(
      tester,
      AppBottomNav(selected: NavTab.bookings, onTap: (_) {}),
      language: 'km',
    );

    expect(find.byTooltip('ទំព័រដើម'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
