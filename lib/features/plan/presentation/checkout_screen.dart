import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../booking/data/booking_dates.dart';
import '../../booking/presentation/booking_widgets.dart';
import '../../listing/presentation/price_text.dart';
import '../../owner/presentation/my_listings_provider.dart';
import '../../owner/presentation/my_properties_screen.dart';
import '../data/plan.dart';
import '../data/plan_repository.dart';
import 'plan_error_text.dart';
import 'plan_providers.dart';
import 'test_mode_note.dart';

// Confirm & Pay for Starter or Pro
class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key, required this.planCode});

  final String planCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final token = session.value;

    if (token != null && ref.watch(isOwnerProvider)) {
      return _Checkout(
        key: ValueKey(token),
        session: token,
        planCode: planCode,
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.checkoutTitle)),
      body: session.isLoading
          ? const LoadingView()
          : NotOwnerView(loggedIn: token != null),
    );
  }
}

class _Checkout extends ConsumerStatefulWidget {
  const _Checkout({super.key, required this.session, required this.planCode});

  final String session;
  final String planCode;

  @override
  ConsumerState<_Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends ConsumerState<_Checkout> {
  int? _picked; // card id, null = the default one
  bool _sending = false;
  Object? _error;
  Invoice? _paid;

  ({String session, String plan}) get _key =>
      (session: widget.session, plan: widget.planCode);

  Future<void> _pay(Invoice invoice, int cardId) async {
    // Set before the first await, so two taps charge once
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final repository = ref.read(planRepositoryProvider);
    try {
      _done(await repository.pay(invoice.id, cardId));
    } catch (error) {
      await _failed(invoice.id, error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _failed(int invoiceId, Object error) async {
    if (!mounted) return;
    final code = error is ApiException ? error.code : null;
    // The charge may have worked: already paid, or the answer got lost
    if (code == 'INVOICE_NOT_PAYABLE' ||
        code == ApiException.networkError ||
        code == 'INTERNAL_ERROR' ||
        code == 'SERVICE_UNAVAILABLE' ||
        code == ApiException.unknownError) {
      try {
        final invoice = await ref
            .read(planRepositoryProvider)
            .getInvoice(invoiceId);
        if (invoice.status == 'PAID') return _done(invoice);
      } catch (_) {
        // The first error is shown
      }
    }
    if (!mounted) return;
    if (code == 'INVOICE_NOT_PAYABLE') ref.invalidate(checkoutProvider(_key));
    if (code == 'PAYMENT_METHOD_NOT_FOUND') {
      _picked = null;
      ref.invalidate(cardsProvider(widget.session));
    }
    setState(() => _error = error);
  }

  void _done(Invoice invoice) {
    if (!mounted) return;
    ref.invalidate(subscriptionProvider);
    ref.invalidate(activeCountProvider);
    ref.invalidate(myListingsProvider);
    setState(() => _paid = invoice);
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/my-properties');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final paid = _paid;

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        appBar: AppBar(title: Text(t.checkoutTitle), centerTitle: true),
        body: paid != null ? _result(paid) : _body(),
      ),
    );
  }

  Widget _result(Invoice invoice) {
    final t = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            CupertinoIcons.checkmark_circle,
            size: 96,
            color: context.colors.success,
          ),
          const SizedBox(height: 8),
          Text(t.paymentDone, textAlign: TextAlign.center, style: headingStyle),
          const SizedBox(height: 8),
          Text(
            t.paymentDoneHint(
              planName(invoice.planCode),
              showDate(invoice.periodEnd),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          AppButton(label: t.done, onPressed: _leave),
        ],
      ),
    );
  }

  // Trying again does not help
  bool _isOldPlan(Object? error) =>
      error is ApiException &&
      (error.code == 'ALREADY_SUBSCRIBED' || error.code == 'PLAN_TOO_LOW');

  Widget _body() {
    final checkout = ref.watch(checkoutProvider(_key));
    // The plan we showed before is old
    ref.listen(checkoutProvider(_key), (previous, next) {
      final error = next.error;
      if (_isOldPlan(error)) {
        ref.invalidate(subscriptionProvider);
        ref.invalidate(activeCountProvider);
      }
    });

    return checkout.when(
      skipLoadingOnRefresh: !checkout.hasError,
      loading: () => const LoadingView(),
      error: (error, stack) => _isOldPlan(error)
          ? EmptyView(message: planErrorText(context, error))
          : ErrorView(
              error: error,
              onRetry: () => ref.invalidate(checkoutProvider(_key)),
            ),
      data: _form,
    );
  }

  Widget _form(Invoice invoice) {
    final t = AppLocalizations.of(context);
    final colors = context.colors;
    final cards = ref.watch(cardsProvider(widget.session));
    final items = cards.value ?? const [];
    final card =
        items.where((c) => c.id == _picked).firstOrNull ?? items.firstOrNull;
    final trialRunning =
        ref.watch(subscriptionProvider(widget.session)).value?.trialRunning ??
        false;
    final total = boldStyle.copyWith(fontSize: 24, color: colors.price);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TestModeNote(),
            BookingPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(planName(invoice.planCode), style: headingStyle),
                  BookingLine(
                    label: t.checkoutPeriod,
                    value:
                        '${showDate(invoice.periodStart)} → ${showDate(invoice.periodEnd)}',
                  ),
                  Divider(color: colors.border),
                  BookingLine(
                    label: t.total,
                    value: moneyText(invoice.amount),
                    style: total,
                  ),
                  if (trialRunning)
                    Text(t.planDaysKept, style: mutedStyle(context)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(t.paymentMethod, style: boldStyle),
            const SizedBox(height: 8),
            if (cards.hasError)
              ErrorView(
                compact: true,
                error: cards.error!,
                onRetry: () => ref.invalidate(cardsProvider(widget.session)),
              )
            else if (cards.value == null)
              const SizedBox(height: 56, child: LoadingView())
            else if (items.isEmpty)
              EmptyView(compact: true, message: t.noCards)
            else
              Material(
                color: colors.card,
                borderRadius: BorderRadius.circular(17),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final item in items)
                      ListTile(
                        leading: const Icon(CupertinoIcons.creditcard),
                        title: Text(item.label),
                        trailing: Icon(
                          item.id == card?.id
                              ? CupertinoIcons.largecircle_fill_circle
                              : CupertinoIcons.circle,
                        ),
                        selected: item.id == card?.id,
                        selectedColor: colors.accent,
                        onTap: _sending
                            ? null
                            : () => setState(() {
                                _picked = item.id;
                                _error = null;
                              }),
                      ),
                  ],
                ),
              ),
            TextButton(
              onPressed: _sending
                  ? null
                  : () => context.push('/payment-methods'),
              style: TextButton.styleFrom(foregroundColor: colors.accent),
              child: Text(t.addOrChangeCard),
            ),
            if (_error != null) ...[
              Text(
                planErrorText(context, _error!),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.danger),
              ),
              const SizedBox(height: 8),
            ],
            AppButton(
              label: t.checkoutTitle,
              loading: _sending,
              onPressed: card == null ? null : () => _pay(invoice, card.id),
            ),
          ],
        ),
      ),
    );
  }
}
