import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/features/category/data/category_repository.dart';

import '../../helpers/fake_adapter.dart';

// Same shape as the example in api-contract.md
const contractExample = '''
[
  {
    "code": "RENTAL",
    "name": "ជួល",
    "imageUrl": null,
    "subcategories": [
      { "code": "ROOM", "name": "បន្ទប់", "defaultPriceUnit": "MONTH" },
      { "code": "CONDO", "name": "ខុនដូ", "defaultPriceUnit": "MONTH" },
      { "code": "APARTMENT", "name": "អាផាតមិន", "defaultPriceUnit": "MONTH" }
    ]
  }
]
''';

CategoryRepository repositoryWith(FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter;
  return CategoryRepository(dio);
}

void main() {
  test('reads the contract example', () async {
    final adapter = FakeAdapter(body: contractExample);

    final categories = await repositoryWith(adapter).getCategories();

    expect(adapter.requests.single.path, '/api/categories');
    expect(categories, hasLength(1));
    final rental = categories.single;
    expect(rental.code, 'RENTAL');
    expect(rental.name, 'ជួល');
    expect(rental.imageUrl, isNull);
    expect(rental.subcategories.map((s) => s.code), [
      'ROOM',
      'CONDO',
      'APARTMENT',
    ]);
    expect(rental.subcategories.first.name, 'បន្ទប់');
    expect(rental.subcategories.first.defaultPriceUnit, 'MONTH');
  });

  test('reads imageUrl when there is one', () async {
    const body =
        '[{"code": "STAY", "name": "Stay", "imageUrl": "https://img/stay.jpg", "subcategories": []}]';

    final categories = await repositoryWith(
      FakeAdapter(body: body),
    ).getCategories();

    expect(categories.single.imageUrl, 'https://img/stay.jpg');
    expect(categories.single.subcategories, isEmpty);
  });

  test('empty list', () async {
    final categories = await repositoryWith(
      FakeAdapter(body: '[]'),
    ).getCategories();

    expect(categories, isEmpty);
  });

  test('error body -> ApiException with the server code', () async {
    final adapter = FakeAdapter(
      statusCode: 404,
      body: '{"code": "NOT_FOUND", "detail": "Not found"}',
    );

    await expectLater(
      repositoryWith(adapter).getCategories(),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NOT_FOUND')),
    );
  });

  test('no network -> ApiException NETWORK_ERROR', () async {
    await expectLater(
      repositoryWith(FakeAdapter.offline()).getCategories(),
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
