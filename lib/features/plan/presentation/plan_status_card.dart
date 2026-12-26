import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../booking/data/booking_dates.dart';
import '../data/plan.dart';
import '../data/plan_repository.dart';
import 'plan_card.dart';
import 'plan_error_text.dart';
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

    final endDate = showDate(phnomPenhToday(plan.endsAt));
    // No plan, late, cancelled, or all places are taken
    final warning = !plan.running
        ? t.noRunningPlan
        : plan.late
        ? t.planLateHint(showDateTime(plan.graceUntil!))
        : plan.cancelAtPeriodEnd
        ? t.planCancelledHint(endDate)
        : count >= plan.listingLimit
        ? t.limitReached
        : null;

    return PlanCard(
      name: planName(plan.planCode),
      badge: !plan.running
          ? t.planEnded
          : plan.late
          ? t.planLate
          : plan.status == 'TRIALING'
          ? t.planTrialRunning
          : t.planActive,
      headline: plan.running
          ? t.daysLeft(plan.daysLeft(DateTime.now()))
          : t.daysLeft(0),
      features: [
        if (plan.running) ...[
          t.listingsUsed(count, plan.listingLimit),
          if (!plan.periodOver)
            plan.renews ? t.planRenewsOn(endDate) : t.planEndsOn(endDate),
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
          Wrap(
            spacing: 8,
            children: [
              if (plan.late)
                FilledButton(
                  onPressed: () =>
                      context.push('/checkout/${plan.unpaidPlanCode}'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(80, 40),
                  ),
                  child: Text(t.payNow),
                )
              else
                FilledButton(
                  onPressed: () => context.push('/plans'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(80, 40),
                  ),
                  child: Text(t.seePlans),
                ),
              if (plan.canCancel(DateTime.now()))
                _CancelButton(session: session, plan: plan, endDate: endDate),
            ],
          ),
        ],
      ),
    );
  }
}

// Cancel asks first, resume does not
class _CancelButton extends ConsumerStatefulWidget {
  const _CancelButton({
    required this.session,
    required this.plan,
    required this.endDate,
  });

  final String session;
  final Subscription plan;
  final String endDate;

  @override
  ConsumerState<_CancelButton> createState() => _CancelButtonState();
}

class _CancelButtonState extends ConsumerState<_CancelButton> {
  bool _sending = false;

  Future<bool?> _confirm() {
    final t = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.cancelPlanTitle),
        content: Text(t.cancelPlanHint(widget.endDate)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.keepPlan),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: Text(t.cancelPlan),
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    final cancel = !widget.plan.cancelAtPeriodEnd;
    if (cancel && await _confirm() != true) return;
    if (_sending || !mounted) return;
    setState(() => _sending = true);
    try {
      await ref.read(planRepositoryProvider).setCancel(cancel);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(planErrorText(context, error))));
      }
    } finally {
      // After an error too, the plan may have changed
      if (mounted) {
        ref.invalidate(subscriptionProvider(widget.session));
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cancelled = widget.plan.cancelAtPeriodEnd;

    return TextButton(
      onPressed: _sending ? null : _send,
      style: TextButton.styleFrom(
        foregroundColor: cancelled
            ? context.colors.accent
            : context.colors.danger,
      ),
      child: Text(cancelled ? t.resumePlan : t.cancelPlan),
    );
  }
}
