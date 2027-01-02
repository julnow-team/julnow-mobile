import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../booking/presentation/booking_widgets.dart';
import '../../booking/presentation/sign_in_view.dart';
import '../../listing/presentation/price_text.dart';
import '../../owner/presentation/become_owner_dialog.dart';
import '../../owner/presentation/owner_mode_provider.dart';
import '../data/plan.dart';
import 'plan_card.dart';
import 'plan_providers.dart';

// Trial, Starter and Pro
class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final token = session.value;

    return Scaffold(
      appBar: AppBar(title: Text(t.plansTitle)),
      body: token != null
          ? _Plans(key: ValueKey(token), session: token)
          : session.isLoading
          ? const LoadingView()
          : SignInView(
              icon: CupertinoIcons.briefcase,
              title: t.signInPlansTitle,
              hint: t.signInPlansHint,
            ),
    );
  }
}

class _Plans extends ConsumerWidget {
  const _Plans({super.key, required this.session});

  final String session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final isOwner = ref.watch(isOwnerProvider);
    final plans = ref.watch(plansProvider(session));
    // A tenant has no subscription yet
    final subscription = isOwner
        ? ref.watch(subscriptionProvider(session))
        : null;

    void retry() {
      ref.invalidate(plansProvider(session));
      ref.invalidate(subscriptionProvider(session));
    }

    final error = plans.error ?? subscription?.error;
    if (error != null) return ErrorView(error: error, onRetry: retry);
    final items = plans.value;
    final current = subscription?.value;
    if (items == null || (isOwner && current == null)) {
      return const LoadingView();
    }
    if (items.isEmpty) return const EmptyView();

    // With no plan given this is only the trial: become an owner
    Future<void> start([Plan? paid]) async {
      final router = GoRouter.of(context);
      final mode = ref.read(ownerModeProvider.notifier);
      if (!isOwner) {
        final upgraded = await showDialog<bool>(
          context: context,
          builder: (context) => BecomeOwnerDialog(
            hint: paid == null ? null : t.becomeOwnerPayHint(paid.name),
          ),
        );
        if (upgraded != true) return;
        await mode.set(true);
        router.go('/my-properties');
      }
      if (paid != null) await router.push('/checkout/${paid.code}');
    }

    final canChoose = current?.canChoosePlan ?? true;
    // Nothing to say when the plan is over
    final note = !isOwner
        ? t.planTenantPaidHint
        : !canChoose
        ? t.planNoChange
        : current!.trialRunning
        ? t.planDaysKept
        : null;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (note != null) Text(note, style: mutedStyle(context)),
        for (final plan in items)
          if (plan.code != 'TRIAL' ||
              !isOwner ||
              (current!.planCode == 'TRIAL' && current.running)) ...[
            const SizedBox(height: 12),
            _card(t, plan, current, isOwner: isOwner, start: start),
          ],
      ],
    );
  }

  Widget _card(
    AppLocalizations t,
    Plan plan,
    Subscription? current, {
    required bool isOwner,
    required Future<void> Function([Plan?]) start,
  }) {
    final trial = plan.code == 'TRIAL';
    final isCurrent =
        current != null && current.running && current.planCode == plan.code;

    Widget? action;
    if (trial && !isOwner) {
      action = FilledButton(
        onPressed: () => start(),
        style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
        child: Text(t.startTrial),
      );
    } else if (!trial && (current?.canPay(plan) ?? true)) {
      action = FilledButton(
        onPressed: () => start(plan),
        style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
        child: Text(t.choosePlan),
      );
    }

    return PlanCard(
      name: plan.name,
      badge: isCurrent
          ? t.currentPlan
          : plan.code == 'PRO'
          ? t.recommended
          : null,
      highlighted: isCurrent,
      headline: moneyText(plan.priceMonthly),
      suffix: trial ? t.trialLength(plan.trialDays) : t.priceMonth,
      features: [
        t.planListings(plan.listingLimit),
        if (trial) ...[
          t.planTrialFree(plan.trialDays),
          t.planNoCardNeeded,
          t.planTrialThenStarter,
        ],
      ],
      action: action,
    );
  }
}
