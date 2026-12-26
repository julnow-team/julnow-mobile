import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'plan.dart';

final planRepositoryProvider = Provider<PlanRepository>((ref) {
  return PlanRepository(ref.watch(dioProvider));
});

// Plans, the own subscription and its payment, see api-contract.md (Payment)
class PlanRepository {
  PlanRepository(this._dio);

  final Dio _dio;

  Future<List<Plan>> getPlans() async {
    final data = await _send(() => _dio.get('/api/subscriptions/plans'));
    return [
      for (final item in data['items'] as List)
        Plan.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<Subscription> getMine() async {
    return Subscription.fromJson(
      await _send(() => _dio.get('/api/subscriptions/me')),
    );
  }

  // Cancel: the plan stays until the end of the period and is not renewed
  Future<void> setCancel(bool cancel) async {
    final action = cancel ? 'cancel' : 'resume';
    await _send(() => _dio.post('/api/subscriptions/$action'));
  }

  // Listings that count against the limit
  Future<int> getActiveCount() async {
    final data = await _send(
      () => _dio.get(
        '/api/listings/mine',
        queryParameters: {'status': 'ACTIVE', 'size': 1},
      ),
    );
    return data['totalItems'] as int;
  }

  // Makes the invoice, nothing is charged yet
  Future<Invoice> checkout(String planCode) async {
    return Invoice.fromJson(
      await _send(
        () => _dio.post(
          '/api/subscriptions/checkout',
          data: {'planCode': planCode},
        ),
      ),
    );
  }

  Future<Invoice> pay(int invoiceId, int paymentMethodId) async {
    final data = await _send(
      () => _dio.post(
        '/api/subscriptions/invoices/$invoiceId/pay',
        data: {'paymentMethodId': paymentMethodId},
      ),
    );
    return Invoice.fromJson(data['invoice'] as Map<String, dynamic>);
  }

  Future<Invoice> getInvoice(int id) async {
    return Invoice.fromJson(
      await _send(() => _dio.get('/api/subscriptions/invoices/$id')),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<Map<String, dynamic>>> Function() call,
  ) async {
    try {
      final response = await call();
      return response.data!;
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
