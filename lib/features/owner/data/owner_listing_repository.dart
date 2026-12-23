import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'my_listing.dart';

final ownerListingRepositoryProvider = Provider<OwnerListingRepository>((ref) {
  return OwnerListingRepository(ref.watch(dioProvider));
});

class OwnerListingRepository {
  OwnerListingRepository(this._dio);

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
}
