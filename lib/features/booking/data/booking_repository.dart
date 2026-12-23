import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'booking.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(dioProvider));
});

class BookingRepository {
  BookingRepository(this._dio);

  // No answer after sending: the booking may or may not exist
  static const noAnswer = 'BOOKING_NO_ANSWER';

  final Dio _dio;

  Future<Booking> create(BookingRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/bookings',
        data: request.toJson(),
      );
      return Booking.fromJson(response.data!);
    } on DioException catch (e) {
      if (_mayBeSaved(e)) throw const ApiException(code: noAnswer);
      throw ApiException.from(e);
    }
  }

  // Own bookings, newest first
  Future<BookingPage> getMine({int page = 0}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/bookings/me',
        queryParameters: {'page': page},
      );
      return BookingPage.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<Booking> getById(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/bookings/$id',
      );
      return Booking.fromJson(response.data!);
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
