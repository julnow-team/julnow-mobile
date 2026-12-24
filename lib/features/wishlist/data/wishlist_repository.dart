import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../listing/data/listing.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepository(ref.watch(dioProvider));
});

// Saved listings of the logged in user (see api-contract.md, Wishlist)
class WishlistRepository {
  WishlistRepository(this._dio);

  final Dio _dio;

  Future<void> save(int listingId) async {
    try {
      await _dio.put<void>('/api/listings/$listingId/wishlist');
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> remove(int listingId) async {
    try {
      await _dio.delete<void>('/api/listings/$listingId/wishlist');
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<Set<int>> getIds() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/listings/wishlist/ids',
      );
      return {...(response.data!['listingIds'] as List).cast<int>()};
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  // Last saved first, same items as the public list
  Future<ListingPage> getSaved({
    String? category,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/listings/wishlist',
        queryParameters: {'category': ?category, 'page': page, 'size': size},
      );
      return ListingPage.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
