import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/l10n/locale_provider.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/core/widgets/coming_soon.dart';
import 'package:julnow_mobile/core/widgets/loading_view.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/category/data/category.dart';
import 'package:julnow_mobile/features/category/data/category_repository.dart';
import 'package:julnow_mobile/features/home/presentation/home_screen.dart';
import 'package:julnow_mobile/features/listing/data/listing.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_card.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_carousel.dart';
import 'package:julnow_mobile/features/listing/presentation/search_field.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/listings.dart';
import '../../helpers/test_app.dart';

const categories = [
  ListingCategory(
    code: 'RENTAL',
    name: 'Rental',
    imageUrl: null,
    subcategories: [
      Subcategory(code: 'ROOM', name: 'Room', defaultPriceUnit: 'MONTH'),
      Subcategory(code: 'CONDO', name: 'Condo', defaultPriceUnit: 'MONTH'),
    ],
  ),
  ListingCategory(
    code: 'STAY',
    name: 'Stay',
    imageUrl: null,
    subcategories: [],
  ),
];

class FixedCategoryRepository implements CategoryRepository {
  @override
  Future<List<ListingCategory>> getCategories() async => categories;
}

const offline = ApiException(code: ApiException.networkError);
const offlineText = "Can't connect. Check your internet and try again.";

// Tall screen, so the lazy list builds every card
Future<void> pumpHome(
  WidgetTester tester,
  FakeListingRepository listings, {
  double height = 4000,
  TokenStorage? tokens,
}) {
  tester.view.physicalSize = Size(440, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return pumpTestApp(
    tester,
    const HomeScreen(),
    overrides: [
      categoryRepositoryProvider.overrideWithValue(FixedCategoryRepository()),
      listingRepositoryProvider.overrideWithValue(listings),
      tokenStorageProvider.overrideWithValue(tokens ?? FakeTokenStorage()),
    ],
  );
}

// The category card, not the section title with the same name
Future<void> tapCategory(WidgetTester tester, String name) async {
  await tester.tap(find.text(name).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a guest sees Log in', (tester) async {
    await pumpHome(tester, FakeListingRepository((call) async => pageOf([])));
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
  });

  testWidgets('a logged in user has no Log in', (tester) async {
    await pumpHome(
      tester,
      FakeListingRepository((call) async => pageOf([])),
      tokens: FakeTokenStorage('abc'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsNothing);
  });

  testWidgets('bell and Filter open Coming soon for a guest', (tester) async {
    await pumpHome(tester, FakeListingRepository((call) async => pageOf([])));
    await tester.pumpAndSettle();

    for (final entry in [
      find.byTooltip('Notifications'),
      find.text('Filter'),
    ]) {
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byType(ComingSoonView), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the app bar and search row fit 320px in Khmer', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      const HomeScreen(),
      language: 'km',
      overrides: [
        categoryRepositoryProvider.overrideWithValue(FixedCategoryRepository()),
        listingRepositoryProvider.overrideWithValue(
          FakeListingRepository((call) async => pageOf([])),
        ),
        tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('ការជូនដំណឹង'), findsOneWidget);
    expect(
      tester
          .getSize(
            find.widgetWithIcon(TextButton, CupertinoIcons.slider_horizontal_3),
          )
          .height,
      tester.getSize(find.byType(SearchField)).height,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading', (tester) async {
    final never = Completer<ListingPage>();
    await pumpHome(tester, FakeListingRepository((call) => never.future));
    await tester.pump();

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('All: 3 per category, an empty category is left out', (
    tester,
  ) async {
    final repository = FakeListingRepository(
      (call) async => call.category == 'RENTAL' ? pageOf([1, 2]) : pageOf([]),
    );
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();

    expect(repository.calls.map((c) => (c.category, c.size)), [
      (null, 50),
      ('RENTAL', 3),
      ('STAY', 3),
    ]);
    expect(find.byType(ListingCard), findsNWidgets(2));
    // Card and section title; Stay has only its card
    expect(find.text('Rental'), findsNWidgets(2));
    expect(find.text('Stay'), findsOneWidget);
  });

  testWidgets('newest properties until the API sends a featured one', (
    tester,
  ) async {
    var items = [
      sampleListing(1, changes: {'category': 'TRAVEL'}),
      sampleListing(2),
      sampleListing(3),
    ];
    final repository = FakeListingRepository(
      (call) async => ListingPage(items: items, page: 0, totalPages: 1),
    );
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();

    List<int> shown() => [
      for (final l
          in tester.widget<ListingCarousel>(find.byType(ListingCarousel)).items)
        l.id,
    ];
    expect(find.text('Newest properties'), findsOneWidget);
    expect(shown(), [2, 3]);

    items = [
      sampleListing(2),
      sampleListing(3, changes: {'isFeatured': true}),
    ];
    await tester.fling(find.text('Categories'), const Offset(0, 2000), 3000);
    await tester.pumpAndSettle();
    expect(find.text('Featured properties'), findsOneWidget);
    expect(find.text('Newest properties'), findsNothing);
    expect(shown(), [3]);
  });

  testWidgets('long texts and the carousel fit 320px in Khmer', (tester) async {
    tester.view.physicalSize = const Size(320, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final items = [
      for (var id = 1; id <= 20; id++)
        sampleListing(
          id,
          title: 'បន្ទប់ជួលធំទូលាយនៅជិតផ្សារទំនើប $id',
          changes: {'area': 'Boeung Keng Kang Ti Muoy', 'isFeatured': true},
        ),
    ];
    await pumpTestApp(
      tester,
      const HomeScreen(),
      language: 'km',
      overrides: [
        categoryRepositoryProvider.overrideWithValue(FixedCategoryRepository()),
        listingRepositoryProvider.overrideWithValue(
          FakeListingRepository(
            (call) async => ListingPage(items: items, page: 0, totalPages: 1),
          ),
        ),
        tokenStorageProvider.overrideWithValue(FakeTokenStorage()),
      ],
    );
    await tester.pumpAndSettle();

    final carousel = find.byType(ListingCarousel);
    expect(tester.widget<ListingCarousel>(carousel).items, hasLength(10));
    expect(
      find.bySemanticsLabel(RegExp('ផ្សារទំនើប 1, Boeung Keng Kang')),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Near You follows the picked province and it is saved', (
    tester,
  ) async {
    final repository = FakeListingRepository(
      (call) async => call.size == 50
          ? ListingPage(
              items: [
                sampleListing(1, changes: {'province': 'Kampot'}),
                sampleListing(2, changes: {'province': ' kampot '}),
                sampleListing(3, changes: {'province': 'Kep'}),
              ],
              page: 0,
              totalPages: 1,
            )
          : pageOf(call.category == 'RENTAL' ? [9] : []),
    );
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('No listings in Phnom Penh yet.'), findsOneWidget);
    expect(find.byType(ListingCard), findsOneWidget);

    await tester.tap(find.text('Current Location'));
    await tester.pumpAndSettle();
    // Kampot is written in two ways but listed once
    expect(find.byType(ListTile), findsNWidgets(3));
    await tester.tap(find.widgetWithText(ListTile, 'Kampot'));
    await tester.pumpAndSettle();

    expect(find.text('Kampot, Cambodia'), findsOneWidget);
    expect(find.byType(ListingCard), findsNWidgets(3));
    final context = tester.element(find.byType(HomeScreen));
    final prefs = ProviderScope.containerOf(context).read(prefsProvider);
    expect(prefs.getString('homeProvince'), 'Kampot');
  });

  testWidgets('All: nothing to show', (tester) async {
    await pumpHome(tester, FakeListingRepository((call) async => pageOf([])));
    await tester.pumpAndSettle();

    expect(find.text('No listings yet.'), findsOneWidget);
  });

  testWidgets('error, then Try again', (tester) async {
    final repository = FakeListingRepository((call) async => throw offline);
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text(offlineText), findsOneWidget);

    repository.answer = (call) async => pageOf([1]);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text(offlineText), findsNothing);
    expect(find.byType(ListingCard), findsWidgets);
  });

  testWidgets('chips filter the list, a new category goes back to All', (
    tester,
  ) async {
    final repository = FakeListingRepository((call) async => pageOf([1]));
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();

    await tapCategory(tester, 'Rental');
    expect(repository.calls.last.category, 'RENTAL');
    expect(repository.calls.last.subcategory, isNull);
    expect(repository.calls.last.size, 10);

    await tester.tap(find.text('Condo'));
    await tester.pumpAndSettle();
    expect(repository.calls.last.subcategory, 'CONDO');

    await tapCategory(tester, 'Stay');
    expect(repository.calls.last.category, 'STAY');
    expect(repository.calls.last.subcategory, isNull);
    expect(find.text('Condo'), findsNothing);
  });

  testWidgets('search waits for typing to stop, clear goes back', (
    tester,
  ) async {
    final repository = FakeListingRepository(
      (call) async => call.q == null ? pageOf([1]) : pageOf([]),
    );
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();
    final before = repository.calls.length;

    await tester.enterText(find.byType(TextField), '  studio ');
    await tester.pump(const Duration(milliseconds: 100));
    expect(repository.calls, hasLength(before));

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(repository.calls.last.q, 'studio');
    expect(repository.calls.last.category, isNull);
    expect(find.text('Nothing found.'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing found.'), findsNothing);
    expect(find.byType(ListingCard), findsWidgets);
  });

  testWidgets('next page is added, no id twice, last page stops', (
    tester,
  ) async {
    final repository = FakeListingRepository(
      (call) async => call.page == 0
          ? pageOf([1, 2], totalPages: 2)
          : pageOf([2, 3], page: 1, totalPages: 2),
    );
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();
    repository.calls.clear();

    await tapCategory(tester, 'Rental');

    expect(repository.calls.map((c) => c.page), [0, 1]);
    expect(find.byType(ListingCard), findsNWidgets(3));
    expect(find.byType(LoadingView), findsNothing);
  });

  testWidgets('next page error keeps the cards, then Try again', (
    tester,
  ) async {
    final repository = FakeListingRepository((call) async {
      if (call.page == 1) throw offline;
      return pageOf([1], totalPages: 2);
    });
    await pumpHome(tester, repository);
    await tester.pumpAndSettle();

    await tapCategory(tester, 'Rental');
    expect(find.byType(ListingCard), findsOneWidget);
    expect(find.text(offlineText), findsOneWidget);

    repository.answer = (call) async => pageOf([2], page: 1, totalPages: 2);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(ListingCard), findsNWidgets(2));
    expect(find.text(offlineText), findsNothing);
  });

  testWidgets('pull to refresh asks for the first page again', (tester) async {
    final repository = FakeListingRepository((call) async => pageOf([1]));
    await pumpHome(tester, repository, height: 900);
    await tester.pumpAndSettle();
    await tapCategory(tester, 'Rental');
    repository.calls.clear();

    await tester.fling(find.text('Categories'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(repository.calls.map((c) => (c.category, c.page)), [('RENTAL', 0)]);
  });
}
