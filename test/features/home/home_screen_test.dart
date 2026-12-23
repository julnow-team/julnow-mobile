import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/core/widgets/loading_view.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/category/data/category.dart';
import 'package:julnow_mobile/features/category/data/category_repository.dart';
import 'package:julnow_mobile/features/home/presentation/home_screen.dart';
import 'package:julnow_mobile/features/listing/data/listing.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_card.dart';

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

  testWidgets('a logged in user can log out and stays on Home', (tester) async {
    final tokens = FakeTokenStorage('abc');
    await pumpHome(
      tester,
      FakeListingRepository((call) async => pageOf([])),
      tokens: tokens,
    );
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsNothing);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(await tokens.read(), isNull);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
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
      ('RENTAL', 3),
      ('STAY', 3),
    ]);
    expect(find.byType(ListingCard), findsNWidgets(2));
    // Card and section title; Stay has only its card
    expect(find.text('Rental'), findsNWidgets(2));
    expect(find.text('Stay'), findsOneWidget);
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
