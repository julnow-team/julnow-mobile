import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/widgets/app_text_field.dart';

import '../../helpers/test_app.dart';

bool obscured(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).obscureText;

void main() {
  testWidgets('label and error text', (tester) async {
    await pumpTestApp(
      tester,
      const AppTextField(label: 'Email', errorText: 'Wrong email'),
    );

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Wrong email'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
    expect(obscured(tester), isFalse);
  });

  testWidgets('password show and hide', (tester) async {
    await pumpTestApp(
      tester,
      const AppTextField(label: 'Password', isPassword: true),
    );
    expect(obscured(tester), isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(obscured(tester), isFalse);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(obscured(tester), isTrue);
  });
}
