import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/app.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/category/data/category_repository.dart';
import 'package:julnow_mobile/features/category/presentation/category_card.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_card.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_carousel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_adapter.dart';
import 'helpers/fake_token_storage.dart';
import 'helpers/listings.dart';

void main() {
  testWidgets('Home shows the category row and changes to Khmer', (
    tester,
  ) async {
    // Not the first start, so the app opens on Home
    SharedPreferences.setMockInitialValues({'startSeen': true});
    final prefs = await SharedPreferences.getInstance();
    // The app's Dio (with Accept-Language) and a fake network, so the test never calls the API
    final adapter = FakeAdapter(
      body:
          '[{"code": "RENTAL", "name": "Rental", "imageUrl": null, "subcategories": []},'
          '{"code": "STAY", "name": "Stay", "imageUrl": null, "subcategories": []},'
          '{"code": "TRAVEL", "name": "Travel", "imageUrl": null, "subcategories": []}]',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
          categoryRepositoryProvider.overrideWith((ref) {
            final dio = ref.watch(dioProvider)..httpClientAdapter = adapter;
            return CategoryRepository(dio);
          }),
          listingRepositoryProvider.overrideWithValue(
            FakeListingRepository((call) async => pageOf([])),
          ),
        ],
        retry: (retryCount, error) => null,
        child: const JulNowApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Phnom Penh, Cambodia'), findsOneWidget);
    expect(find.text('No listings yet.'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.widgetWithText(AllCategoriesCard, 'All'), findsOneWidget);
    for (final name in ['Rental', 'Stay', 'Travel']) {
      expect(find.widgetWithText(CategoryCard, name), findsOneWidget);
    }
    expect(
      tester.widget<AllCategoriesCard>(find.byType(AllCategoriesCard)).selected,
      isTrue,
    );

    await tester.tap(find.text('Stay'));
    await tester.pump();
    expect(
      tester
          .widget<CategoryCard>(find.widgetWithText(CategoryCard, 'Stay'))
          .selected,
      isTrue,
    );
    expect(
      tester.widget<AllCategoriesCard>(find.byType(AllCategoriesCard)).selected,
      isFalse,
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ខ្មែរ'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ទំព័រដើម'));
    await tester.pumpAndSettle();

    expect(find.text('ប្រភេទ'), findsOneWidget);
    expect(find.text('ចូលគណនី'), findsOneWidget);
    expect(find.text('ទាំងអស់'), findsOneWidget);
    expect(prefs.getString('language'), 'km');
    // The categories load again after the language change
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.last.headers['Accept-Language'], 'km');

    await tester.tap(find.text('ចូលគណនី'));
    await tester.pumpAndSettle();
    expect(find.byType(AllCategoriesCard), findsNothing);
  });

  testWidgets('a Home card opens the detail and back returns', (tester) async {
    // Phone width, tall enough for the card and the title under the photo
    tester.view.physicalSize = const Size(440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'startSeen': true});
    final prefs = await SharedPreferences.getInstance();
    final listings = FakeListingRepository(
      (call) async => pageOf([31]),
      detail: (id) async => sampleDetail(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
          categoryRepositoryProvider.overrideWith((ref) {
            final dio = ref.watch(dioProvider)
              ..httpClientAdapter = FakeAdapter(
                body:
                    '[{"code": "RENTAL", "name": "Rental", "imageUrl": null, "subcategories": []}]',
              );
            return CategoryRepository(dio);
          }),
          listingRepositoryProvider.overrideWithValue(listings),
        ],
        retry: (retryCount, error) => null,
        child: const JulNowApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ListingCard).first);
    await tester.pumpAndSettle();
    expect(listings.detailCalls, [31]);
    expect(find.text('Studio near AEON Mall'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ListingCard), findsWidgets);

    await tester.tap(find.byType(ListingCarousel));
    await tester.pumpAndSettle();
    expect(listings.detailCalls, hasLength(2));
    expect(listings.detailCalls.last, 31);
  });
}
