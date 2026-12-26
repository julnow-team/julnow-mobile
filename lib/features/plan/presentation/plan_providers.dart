import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/card_repository.dart';
import '../data/payment_card.dart';
import '../data/plan.dart';
import '../data/plan_repository.dart';

// All keyed by the access token, so another login never sees these

final plansProvider = FutureProvider.autoDispose.family<List<Plan>, String>(
  (ref, session) => ref.watch(planRepositoryProvider).getPlans(),
);

final subscriptionProvider = FutureProvider.autoDispose
    .family<Subscription, String>(
      (ref, session) => ref.watch(planRepositoryProvider).getMine(),
    );

final activeCountProvider = FutureProvider.autoDispose.family<int, String>(
  (ref, session) => ref.watch(planRepositoryProvider).getActiveCount(),
);

final cardsProvider = FutureProvider.autoDispose
    .family<List<PaymentCard>, String>(
      (ref, session) => ref.watch(cardRepositoryProvider).getCards(),
    );

final checkoutProvider = FutureProvider.autoDispose
    .family<Invoice, ({String session, String plan})>(
      (ref, key) => ref.watch(planRepositoryProvider).checkout(key.plan),
    );
