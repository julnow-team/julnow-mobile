import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/widgets/app_button.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('tap, loading and disabled', (tester) async {
    var taps = 0;
    Future<void> pump({bool loading = false, bool enabled = true}) {
      return pumpTestApp(
        tester,
        AppButton(
          label: 'Save',
          loading: loading,
          onPressed: enabled ? () => taps++ : null,
        ),
      );
    }

    await pump();
    await tester.tap(find.byType(AppButton));
    expect(taps, 1);

    await pump(loading: true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.byType(AppButton));
    expect(taps, 1);

    await pump(enabled: false);
    await tester.tap(find.byType(AppButton));
    expect(taps, 1);
  });
}
