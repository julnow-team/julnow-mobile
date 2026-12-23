import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';

import '../../helpers/fake_adapter.dart';

// Same shape as the example in api-contract.md
const contractExample = '''
{
  "items": [
    {
      "id": 31,
      "title": "Studio near AEON Mall",
      "category": "RENTAL",
      "subcategory": "ROOM",
      "price": 250.00,
      "priceUnit": "MONTH",
      "discountType": "NONE",
      "discountValue": 0.00,
      "province": "Phnom Penh",
      "area": null,
      "availability": "AVAILABLE",
      "coverUrl": null,
      "ratingAvg": 4.5,
      "ratingCount": 12,
      "createdAt": "2026-12-01T08:30:00Z"
    }
  ],
  "page": 0, "size": 10, "totalItems": 1, "totalPages": 1
}
''';

const emptyPage =
    '{"items": [], "page": 0, "size": 10, "totalItems": 0, "totalPages": 0}';

ListingRepository repositoryWith(FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter;
  return ListingRepository(dio);
}

void main() {
  test('reads the contract example, null filters are not sent', () async {
    final adapter = FakeAdapter(body: contractExample);

    final page = await repositoryWith(adapter).getListings();

    expect(adapter.requests.single.path, '/api/listings');
    expect(adapter.requests.single.queryParameters, {'page': 0, 'size': 10});
    expect(page.totalPages, 1);
    expect(page.items.single.title, 'Studio near AEON Mall');
    expect(page.items.single.area, isNull);
    expect(page.items.single.coverUrl, isNull);
  });

  test('sends the filters', () async {
    final adapter = FakeAdapter(body: emptyPage);

    final page = await repositoryWith(adapter).getListings(
      category: 'RENTAL',
      subcategory: 'ROOM',
      q: 'studio',
      page: 2,
      size: 3,
    );

    expect(adapter.requests.single.queryParameters, {
      'category': 'RENTAL',
      'subcategory': 'ROOM',
      'q': 'studio',
      'page': 2,
      'size': 3,
    });
    expect(page.items, isEmpty);
  });

  test('error body -> ApiException with the server code', () async {
    final adapter = FakeAdapter(
      statusCode: 400,
      body: '{"code": "VALIDATION_FAILED", "detail": "size"}',
    );

    await expectLater(
      repositoryWith(adapter).getListings(),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'VALIDATION_FAILED'),
      ),
    );
  });

  test('no network -> ApiException NETWORK_ERROR', () async {
    await expectLater(
      repositoryWith(FakeAdapter.offline()).getListings(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiException.networkError,
        ),
      ),
    );
  });
}
