import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/features/listing/data/listing.dart';
import 'package:julnow_mobile/features/listing/presentation/listing_card.dart';

import '../../helpers/test_app.dart';

Listing listing({
  num price = 250.00,
  String priceUnit = 'MONTH',
  String discountType = 'NONE',
  num discountValue = 0.00,
  String? area = 'BKK1',
}) {
  return Listing.fromJson({
    'id': 31,
    'title': 'Studio near AEON Mall',
    'category': 'RENTAL',
    'subcategory': 'ROOM',
    'price': price,
    'priceUnit': priceUnit,
    'discountType': discountType,
    'discountValue': discountValue,
    'province': 'Phnom Penh',
    'area': area,
    'availability': 'AVAILABLE',
    'coverUrl': null,
    'ratingAvg': 4.5,
    'ratingCount': 12,
    'createdAt': '2026-12-01T08:30:00Z',
  });
}

Future<void> pumpCard(
  WidgetTester tester,
  Listing item, {
  String language = 'en',
  VoidCallback? onTap,
}) {
  return pumpTestApp(
    tester,
    ListingCard(listing: item, onTap: onTap),
    language: language,
  );
}

void main() {
  test('fromJson reads the contract fields', () {
    final item = listing(price: 250, area: null);

    expect(item.id, 31);
    expect(item.price, 250.0);
    expect(item.area, isNull);
    expect(item.coverUrl, isNull);
    expect(item.createdAt, DateTime.utc(2026, 12, 1, 8, 30));
  });

  testWidgets('title, place, price, placeholder and tap', (tester) async {
    var taps = 0;
    await pumpCard(tester, listing(), onTap: () => taps++);

    expect(find.text('Studio near AEON Mall'), findsOneWidget);
    expect(find.text('BKK1, Phnom Penh'), findsOneWidget);
    expect(find.text(r'$250'), findsOneWidget);
    expect(find.text('/month'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.photo), findsOneWidget);

    await tester.tap(find.byType(ListingCard));
    expect(taps, 1);
  });

  testWidgets('cents, no area, percent discount, Khmer unit', (tester) async {
    await pumpCard(
      tester,
      listing(
        price: 12.5,
        priceUnit: 'NIGHT',
        discountType: 'PERCENT',
        discountValue: 10.00,
        area: null,
      ),
      language: 'km',
    );

    expect(find.text(r'$12.50'), findsOneWidget);
    expect(find.text('/យប់'), findsOneWidget);
    expect(find.text('-10%'), findsOneWidget);
    expect(find.text('Phnom Penh'), findsOneWidget);
  });

  testWidgets('amount discount and unknown unit', (tester) async {
    await pumpCard(
      tester,
      listing(priceUnit: 'WEEK', discountType: 'AMOUNT', discountValue: 20),
    );

    expect(find.text(r'$20 off'), findsOneWidget);
    expect(find.textContaining('/'), findsNothing);
  });
}
