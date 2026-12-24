import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/features/wishlist/data/wishlist_repository.dart';

import '../../helpers/fake_adapter.dart';

WishlistRepository repository(FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter;
  return WishlistRepository(dio);
}

void main() {
  test('save and remove call the listing', () async {
    final adapter = FakeAdapter(statusCode: 204, body: '');

    await repository(adapter).save(31);
    await repository(adapter).remove(31);

    expect(
      [for (final r in adapter.requests) '${r.method} ${r.path}'],
      ['PUT /api/listings/31/wishlist', 'DELETE /api/listings/31/wishlist'],
    );
  });

  test('ids', () async {
    final adapter = FakeAdapter(body: '{"listingIds": [31, 12]}');

    expect(await repository(adapter).getIds(), {31, 12});
    expect(adapter.requests.single.path, '/api/listings/wishlist/ids');
  });

  test('the list sends the page, and the category only when chosen', () async {
    final adapter = FakeAdapter(
      body: '{"items": [], "page": 1, "totalPages": 2}',
    );

    final page = await repository(adapter).getSaved(page: 1);
    await repository(adapter).getSaved(category: 'STAY');

    expect(page.page, 1);
    expect(adapter.requests[0].path, '/api/listings/wishlist');
    expect(adapter.requests[0].queryParameters, {'page': 1, 'size': 10});
    expect(adapter.requests[1].queryParameters['category'], 'STAY');
  });

  test('the error code is kept', () async {
    final adapter = FakeAdapter(
      statusCode: 404,
      body: '{"code": "LISTING_NOT_FOUND"}',
    );

    await expectLater(
      repository(adapter).save(31),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'LISTING_NOT_FOUND'),
      ),
    );
  });
}
