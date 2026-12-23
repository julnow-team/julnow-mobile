import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'listing.dart';
import 'listing_detail.dart';

final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  return ListingRepository(ref.watch(dioProvider));
});

class ListingRepository {
  ListingRepository(this._dio);

  final Dio _dio;

  // Public endpoint, newest first. A filter that is null is not sent.
  Future<ListingPage> getListings({
    String? category,
    String? subcategory,
    String? q,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/listings',
        queryParameters: {
          'category': ?category,
          'subcategory': ?subcategory,
          'q': ?q,
          'page': page,
          'size': size,
        },
      );
      return ListingPage.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<ListingDetail> getListing(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/listings/$id',
      );
      return ListingDetail.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
