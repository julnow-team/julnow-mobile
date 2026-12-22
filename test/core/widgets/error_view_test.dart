import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/l10n/gen/app_localizations.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/core/widgets/error_view.dart';

Widget wrap(Widget child, {String language = 'en'}) {
  return MaterialApp(
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('shows the text for the code, not the server detail', (
    tester,
  ) async {
    const error = ApiException(
      code: 'SERVICE_UNAVAILABLE',
      statusCode: 503,
      detail: 'listing-service is not running',
    );
    await tester.pumpWidget(wrap(ErrorView(error: error, onRetry: () {})));

    expect(
      find.text('Something went wrong. Please try again later.'),
      findsOneWidget,
    );
    expect(find.text('listing-service is not running'), findsNothing);
  });

  testWidgets('codes map to their text', (tester) async {
    final cases = {
      ApiException.networkError:
          "Can't connect. Check your internet and try again.",
      'UNAUTHORIZED': 'Please log in again.',
      'FORBIDDEN': 'You are not allowed to do this.',
      'NOT_FOUND': 'Not found.',
      'INTERNAL_ERROR': 'Something went wrong. Please try again later.',
      'SOME_NEW_CODE': 'Something went wrong. Please try again.',
    };
    for (final entry in cases.entries) {
      await tester.pumpWidget(
        wrap(
          ErrorView(
            error: ApiException(code: entry.key),
            onRetry: () {},
          ),
        ),
      );
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
    }
  });

  testWidgets('a non-API error shows the general text', (tester) async {
    await tester.pumpWidget(
      wrap(ErrorView(error: StateError('x'), onRetry: () {})),
    );

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('Khmer text and Try again calls onRetry', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      wrap(
        ErrorView(
          error: const ApiException(code: ApiException.networkError),
          onRetry: () => retries++,
        ),
        language: 'km',
      ),
    );

    expect(
      find.text('ភ្ជាប់មិនបានទេ។ សូមពិនិត្យអ៊ីនធឺណិត ហើយព្យាយាមម្តងទៀត។'),
      findsOneWidget,
    );
    await tester.tap(find.text('ព្យាយាមម្តងទៀត'));
    expect(retries, 1);
  });
}
