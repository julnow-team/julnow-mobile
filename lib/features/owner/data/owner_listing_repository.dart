import 'dart:typed_data';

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

  // No answer after POST: the listing or photo may or may not be saved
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

  // One photo per call, the answer of all three is the whole photo list
  Future<List<ListingPhoto>> uploadPhoto(int id, Uint8List bytes) async {
    try {
      final response = await _dio.post<List<dynamic>>(
        '/api/listings/$id/photos',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
        }),
        // A photo takes longer than the other calls
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      return ListingPhoto.listFromJson(response.data!);
    } on DioException catch (e) {
      if (_mayBeSaved(e)) throw const ApiException(code: noAnswer);
      // A proxy may answer 413 without our code
      if (e.response?.statusCode == 413) {
        throw const ApiException(code: 'PHOTO_TOO_LARGE', statusCode: 413);
      }
      throw ApiException.from(e);
    }
  }

  Future<List<ListingPhoto>> deletePhoto(int id, int photoId) {
    return _photos(() => _dio.delete('/api/listings/$id/photos/$photoId'));
  }

  // The first id becomes the cover
  Future<List<ListingPhoto>> orderPhotos(int id, List<int> photoIds) {
    return _photos(
      () => _dio.put(
        '/api/listings/$id/photos/order',
        data: {'photoIds': photoIds},
      ),
    );
  }

  Future<List<ListingPhoto>> _photos(
    Future<Response<List<dynamic>>> Function() call,
  ) async {
    try {
      final response = await call();
      return ListingPhoto.listFromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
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
