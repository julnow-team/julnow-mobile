import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'listing_request.dart';
import 'my_listing.dart';
import 'owner_listing.dart';

final ownerListingRepositoryProvider = Provider<OwnerListingRepository>((ref) {
  return OwnerListingRepository(ref.watch(dioProvider));
});

class OwnerListingRepository {
  OwnerListingRepository(this._dio);

  // No answer after POST: the listing may or may not exist
  static const noAnswer = 'LISTING_NO_ANSWER';

  final Dio _dio;

  // Own listings, newest first. No status means all of them.
  Future<MyListingPage> getMine({String? status, int page = 0}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/listings/mine',
        queryParameters: {'status': ?status, 'page': page},
      );
      return MyListingPage.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<OwnerListing> getOne(int id) {
    return _send(() => _dio.get('/api/listings/mine/$id'));
  }

  Future<OwnerListing> create(ListingRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/listings',
        data: request.toJson(),
      );
      return OwnerListing.fromJson(response.data!);
    } on DioException catch (e) {
      if (_mayBeSaved(e)) throw const ApiException(code: noAnswer);
      throw ApiException.from(e);
    }
  }

  Future<OwnerListing> update(int id, ListingRequest request) {
    return _send(() => _dio.put('/api/listings/$id', data: request.toJson()));
  }

  // Sends a CHANGES_REQUESTED listing back to review
  Future<OwnerListing> resubmit(int id) {
    return _send(() => _dio.post('/api/listings/$id/resubmit'));
  }

  Future<OwnerListing> _send(
    Future<Response<Map<String, dynamic>>> Function() call,
  ) async {
    try {
      final response = await call();
      return OwnerListing.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  // A connection error or a connect timeout means nothing was sent
  bool _mayBeSaved(DioException e) {
    return switch (e.type) {
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.unknown => true,
      DioExceptionType.badResponse => e.response?.statusCode == 504,
      _ => false,
    };
  }
}
