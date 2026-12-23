import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/widgets/app_bottom_nav.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows the selected item and reports taps', (tester) async {
    int? tapped;
    await pumpTestApp(
      tester,
      AppBottomNav(selectedIndex: 0, onTap: (index) => tapped = index),
    );

    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byTooltip('Bookings'));
    expect(tapped, 3);
  });

  testWidgets('Khmer labels, narrow screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpTestApp(
      tester,
      AppBottomNav(selectedIndex: 4, onTap: (_) {}),
      language: 'km',
    );

    expect(find.byTooltip('ទំព័រដើម'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
