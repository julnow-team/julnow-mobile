import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../booking/data/booking_dates.dart';
import '../data/plan.dart';
import 'plan_card.dart';
import 'plan_providers.dart';

// The own plan on top of My Properties
class PlanStatusCard extends ConsumerWidget {
  const PlanStatusCard({super.key, required this.session});

  final String session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final subscription = ref.watch(subscriptionProvider(session));
    final used = ref.watch(activeCountProvider(session));

    final error = subscription.error ?? used.error;
    if (error != null) {
      return ErrorView(
        compact: true,
        error: error,
        onRetry: () {
          ref.invalidate(subscriptionProvider(session));
          ref.invalidate(activeCountProvider(session));
        },
      );
    }
    final plan = subscription.value;
    final count = used.value;
    if (plan == null || count == null) {
      return const SizedBox(height: 80, child: LoadingView());
    }

    // No plan, or all places are taken
    final warning = !plan.running
        ? t.noRunningPlan
        : count >= plan.listingLimit
        ? t.limitReached
        : null;

    return PlanCard(
      name: planName(plan.planCode),
      badge: !plan.running
          ? t.planEnded
          : switch (plan.status) {
              'TRIALING' => t.planTrialRunning,
              'ACTIVE' => t.planActive,
              _ => t.planCancelled,
            },
      headline: plan.running
          ? t.daysLeft(plan.daysLeft(DateTime.now()))
          : t.daysLeft(0),
      features: [
        if (plan.running) ...[
          t.listingsUsed(count, plan.listingLimit),
          t.planEndsOn(showDate(phnomPenhToday(plan.endsAt))),
        ],
      ],
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (warning != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                warning,
                style: TextStyle(color: context.colors.warning),
              ),
            ),
          FilledButton(
            onPressed: () => context.push('/plans'),
            style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
            child: Text(t.seePlans),
          ),
        ],
      ),
    );
  }
}
