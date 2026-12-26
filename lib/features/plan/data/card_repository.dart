import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'payment_card.dart';

final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return CardRepository(ref.watch(dioProvider));
});

// The numbers the server takes. Any other one never leaves the phone.
const testCardNumbers = {
  '4242424242424242',
  '4000000000000002',
  '4000000000009995',
};

class CardRepository {
  CardRepository(this._dio);

  static const _path = '/api/auth/me/payment-methods';

  final Dio _dio;

  // The default card first
  Future<List<PaymentCard>> getCards() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(_path);
      return [
        for (final item in response.data!['items'] as List)
          PaymentCard.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  // The number is only passed on, never kept or logged
  Future<void> addCard({
    required String number,
    required int expMonth,
    required int expYear,
  }) async {
    try {
      await _dio.post<void>(
        _path,
        data: {'cardNumber': number, 'expMonth': expMonth, 'expYear': expYear},
      );
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> setDefault(int id) async {
    try {
      await _dio.put<void>('$_path/$id/default');
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> deleteCard(int id) async {
    try {
      await _dio.delete<void>('$_path/$id');
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
