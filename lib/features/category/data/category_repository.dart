import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(dioProvider));
});

class CategoryRepository {
  CategoryRepository(this._dio);

  final Dio _dio;

  // Public endpoint, the language comes from the Accept-Language header
  Future<List<ListingCategory>> getCategories() async {
    try {
      final response = await _dio.get<List<dynamic>>('/api/categories');
      return (response.data ?? [])
          .map((e) => ListingCategory.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
