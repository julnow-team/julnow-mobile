import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/core/theme/app_colors.dart';
import 'package:julnow_mobile/core/widgets/coming_soon.dart';
import 'package:julnow_mobile/core/widgets/line_icon.dart';
import 'package:julnow_mobile/core/widgets/loading_view.dart';
import 'package:julnow_mobile/features/category/data/category.dart';
import 'package:julnow_mobile/features/category/data/category_repository.dart';
import 'package:julnow_mobile/features/listing/data/listing_detail.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_detail_screen.dart';
import 'package:julnow_mobile/features/wishlist/presentation/heart_button.dart';

import '../../helpers/fake_adapter.dart';
import '../../helpers/listings.dart';
import '../../helpers/test_app.dart';

class FixedCategoryRepository implements CategoryRepository {
  @override
  Future<List<ListingCategory>> getCategories() async => const [
    ListingCategory(
      code: 'RENTAL',
      name: 'Rental',
      imageUrl: null,
      subcategories: [
        Subcategory(code: 'ROOM', name: 'Room', defaultPriceUnit: 'MONTH'),
      ],
    ),
    ListingCategory(
      code: 'TRAVEL',
      name: 'Travel',
      imageUrl: null,
      subcategories: [
        Subcategory(code: 'MOTO', name: 'Motorbike', defaultPriceUnit: 'DAY'),
        Subcategory(code: 'BIKE', name: 'Bicycle', defaultPriceUnit: 'DAY'),
      ],
    ),
  ];
}

Finder lineIcon(LineIconShape shape) =>
    find.byWidgetPredicate((w) => w is LineIcon && w.shape == shape);

// Tall screen, so the whole detail is built
Future<FakeListingRepository> pumpDetail(
  WidgetTester tester,
  Future<ListingDetail> Function(int id) detail, {
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(440, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = FakeListingRepository(
    (call) async => pageOf([]),
    detail: detail,
  );
  await pumpTestApp(
    tester,
    const ListingDetailScreen(id: 31),
    language: language,
    overrides: [
      categoryRepositoryProvider.overrideWithValue(FixedCategoryRepository()),
      listingRepositoryProvider.overrideWithValue(repository),
    ],
  );
  return repository;
}

void main() {
  test('repository reads the detail, photos in sortOrder', () async {
    final adapter = FakeAdapter(
      body: jsonEncode(
        detailJson({
          'photos': [
            {'url': 'b.jpg', 'sortOrder': 1},
            {'url': 'a.jpg', 'sortOrder': 0},
          ],
        }),
      ),
    );
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter;

    final listing = await ListingRepository(dio).getListing(31);

    expect(adapter.requests.single.path, '/api/listings/31');
    expect(listing.photos, ['a.jpg', 'b.jpg']);
    expect(listing.property!.sizeM2, 28.0);
    expect(listing.vehicle, isNull);
    expect(listing.feeValue, 5.0);
  });

  test('fields the owner left empty are null', () {
    final listing = sampleDetail({
      'description': null,
      'maxGuests': null,
      'area': null,
      'address': null,
      'ratingAvg': null,
      'property': null,
    });

    expect(listing.property, isNull);
    expect(listing.maxGuests, isNull);
  });

  testWidgets('loading', (tester) async {
    final never = Completer<ListingDetail>();
    await pumpDetail(tester, (id) => never.future);
    await tester.pump();

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('a property shows its boxes, rows and owner row', (tester) async {
    final repository = await pumpDetail(tester, (id) async => sampleDetail());
    await tester.pumpAndSettle();

    expect(repository.detailCalls, [31]);
    expect(find.text('Studio near AEON Mall'), findsOneWidget);
    expect(find.text('Street 57, BKK1, Phnom Penh'), findsOneWidget);
    expect(find.textContaining(r'$250 /month'), findsOneWidget);
    expect(find.text('4.5 (12)'), findsOneWidget);
    expect(find.text('1 Bed'), findsOneWidget);
    expect(find.text('2 Baths'), findsOneWidget);
    expect(find.text('Room'), findsOneWidget);
    expect(find.text('Fully furnished'), findsOneWidget);
    expect(find.text('5 years'), findsOneWidget);
    expect(find.text('Available'), findsNothing);
    // Only the word, the API sends no name or photo
    expect(find.text('Owner'), findsOneWidget);
    // No photo: the placeholder and no counter
    expect(find.byIcon(CupertinoIcons.photo), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('a vehicle shows model, spec and availability', (tester) async {
    await pumpDetail(
      tester,
      (id) async => sampleDetail({
        'category': 'TRAVEL',
        'subcategory': 'MOTO',
        'priceUnit': 'DAY',
        'discountType': 'PERCENT',
        'discountValue': 10,
        'property': null,
        'vehicle': {
          'make': 'Honda',
          'model': 'PCX',
          'year': 2022,
          'spec': '157cc',
        },
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('Model: Honda PCX - 2022'), findsOneWidget);
    expect(find.text('157cc'), findsOneWidget);
    expect(lineIcon(LineIconShape.moto), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.house_alt), findsNothing);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('-10%'), findsOneWidget);
    expect(find.text('Bedrooms'), findsNothing);
  });

  testWidgets('a bicycle has a bicycle as type icon', (tester) async {
    await pumpDetail(
      tester,
      (id) async => sampleDetail({
        'category': 'TRAVEL',
        'subcategory': 'BIKE',
        'property': null,
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bicycle'), findsOneWidget);
    expect(lineIcon(LineIconShape.bike), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.house_alt), findsNothing);
  });

  testWidgets('swipe moves to the next photo, Khmer texts', (tester) async {
    await pumpDetail(
      tester,
      (id) async => sampleDetail({
        'availability': 'OCCUPIED',
        'photos': [
          {'url': 'http://test/0.jpg', 'sortOrder': 0},
          {'url': 'http://test/1.jpg', 'sortOrder': 1},
        ],
      }),
      language: 'km',
    );
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('មិនទំនេរ'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('2/2'), findsOneWidget);
  });

  testWidgets('the photo counter is never under the top buttons', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      (id) async => sampleDetail({
        'photos': [
          {'url': 'http://test/0.jpg', 'sortOrder': 0},
          {'url': 'http://test/1.jpg', 'sortOrder': 1},
        ],
      }),
    );
    tester.view.physicalSize = const Size(320, 600);
    await tester.pumpAndSettle();

    // Just before the solid bar comes, the counter is next to the buttons
    await tester.drag(find.byType(ListView), const Offset(0, -170));
    await tester.pumpAndSettle();

    final counter = tester.getRect(find.text('1/2'));
    final menu = tester.getRect(find.byTooltip('More options'));
    final heart = tester.getRect(find.byType(HeartButton));
    final back = tester.getRect(find.byType(BackButton));
    expect(counter.top, lessThan(menu.bottom));
    for (final button in [menu, heart, back]) {
      expect(counter.overlaps(button), isFalse);
    }
    expect(heart.center.dy, back.center.dy);
  });

  testWidgets('tabs, menu and Message open Coming soon', (tester) async {
    await pumpDetail(tester, (id) async => sampleDetail());
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> opensAndCloses(Finder finder) async {
      await tap(finder);
      expect(find.byType(ComingSoonView), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(ComingSoonView), findsNothing);
    }

    await tap(find.text('Overview'));
    expect(find.byType(ComingSoonView), findsNothing);
    for (final name in ['Amenities', 'Location', 'Reviews', 'Message']) {
      await opensAndCloses(find.text(name));
    }
    for (final item in ['Share', 'Report', 'Block']) {
      await tap(find.byTooltip('More options'));
      expect(find.byIcon(Icons.share_outlined), findsOneWidget);
      await opensAndCloses(find.text(item));
    }
  });

  testWidgets('a vehicle fits 320px in Khmer', (tester) async {
    await pumpDetail(
      tester,
      (id) async => sampleDetail({'category': 'TRAVEL', 'property': null}),
      language: 'km',
    );
    tester.view.physicalSize = const Size(320, 2000);
    await tester.pumpAndSettle();

    expect(find.text('បរិក្ខារ'), findsOneWidget);
    expect(find.text('ផ្ញើសារ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('404: the listing is gone, no retry', (tester) async {
    await pumpDetail(
      tester,
      (id) async =>
          throw const ApiException(code: 'LISTING_NOT_FOUND', statusCode: 404),
    );
    await tester.pumpAndSettle();

    expect(find.text('This listing is no longer available.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('error, then Try again', (tester) async {
    final repository = await pumpDetail(
      tester,
      (id) async => throw const ApiException(code: ApiException.networkError),
    );
    await tester.pumpAndSettle();

    repository.detail = (id) async => sampleDetail();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Studio near AEON Mall'), findsOneWidget);
  });

  testWidgets('scrolled text stays under the top bar', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 40);
    await pumpDetail(tester, (id) async => sampleDetail());
    tester.view.physicalSize = const Size(440, 600);
    await tester.pumpAndSettle();
    final bar = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == AppColors.background,
    );
    expect(bar, findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(tester.getRect(bar), const Rect.fromLTWH(0, 0, 440, 104));
    expect(tester.getRect(find.byType(BackButton)).bottom, lessThan(104));

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(bar, findsNothing);
  });
}
