import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/widgets/coming_soon.dart';

import '../../helpers/test_app.dart';

void main() {
  for (final (language, title, text) in [
    (
      'en',
      'Coming soon',
      'This feature is still in development. It will be available in the next version.',
    ),
    ('km', 'ឆាប់ៗនេះ', 'មុខងារនេះកំពុងអភិវឌ្ឍ ហើយនឹងមានក្នុងកំណែបន្ទាប់។'),
  ]) {
    testWidgets('the sheet opens and closes, $language', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showComingSoon(
              context,
              icon: CupertinoIcons.slider_horizontal_3,
            ),
            child: const Text('open'),
          ),
        ),
        language: language,
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.text(text), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.slider_horizontal_3), findsOneWidget);
      expect(tester.takeException(), isNull);

      // A tap above the sheet
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(ComingSoonView), findsNothing);
    });
  }
}
