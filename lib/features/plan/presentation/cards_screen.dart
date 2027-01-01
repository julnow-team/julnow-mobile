import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../booking/presentation/booking_widgets.dart';
import '../../owner/presentation/my_properties_screen.dart';
import '../data/card_repository.dart';
import '../data/payment_card.dart';
import 'plan_error_text.dart';
import 'plan_providers.dart';
import 'test_mode_note.dart';

// Payment methods: the saved test cards and the form for a new one
class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final token = session.value;

    return Scaffold(
      appBar: AppBar(title: Text(t.paymentMethods)),
      body: token != null && ref.watch(isOwnerProvider)
          ? _Cards(key: ValueKey(token), session: token)
          : session.isLoading
          ? const LoadingView()
          : NotOwnerView(loggedIn: token != null),
    );
  }
}

class _Cards extends ConsumerStatefulWidget {
  const _Cards({super.key, required this.session});

  final String session;

  @override
  ConsumerState<_Cards> createState() => _CardsState();
}

class _CardsState extends ConsumerState<_Cards> {
  // The card number and CVV live only in these two, until submit
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();

  bool _sending = false;
  // A new field has no undo history, so a cleared number can't come back
  int _submits = 0;
  bool _numberWrong = false;
  bool _expiryWrong = false;
  bool _cvvWrong = false;
  Object? _error;

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_sending) return;
    final number = _number.text.replaceAll(' ', '');
    final cvvOk = RegExp(r'^\d{3}$').hasMatch(_cvv.text);
    // Cleared at once, whatever happens next. The CVV is never sent.
    _number.clear();
    _cvv.clear();

    final expiry = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(_expiry.text);
    final month = int.tryParse(expiry?.group(1) ?? '') ?? 0;
    setState(() {
      _submits++;
      _numberWrong = number.length != 16;
      _expiryWrong = month < 1 || month > 12;
      _cvvWrong = !cvvOk;
      _error = null;
    });
    if (_numberWrong || _expiryWrong || _cvvWrong) return;
    if (!testCardNumbers.contains(number)) {
      setState(() => _error = const ApiException(code: 'TEST_CARD_ONLY'));
      return;
    }

    FocusScope.of(context).unfocus();
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await ref
          .read(cardRepositoryProvider)
          .addCard(
            number: number,
            expMonth: month,
            expYear: 2000 + int.parse(expiry!.group(2)!),
          );
      if (!mounted) return;
      _expiry.clear();
      messenger.showSnackBar(SnackBar(content: Text(t.cardSaved)));
    });
  }

  Future<void> _delete(PaymentCard card) async {
    final t = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteCardTitle),
        content: Text(card.label),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(() => ref.read(cardRepositoryProvider).deleteCard(card.id));
  }

  // One call at a time, then the list loads again
  Future<void> _run(Future<void> Function() call) async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await call();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) {
        ref.invalidate(cardsProvider(widget.session));
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final colors = context.colors;
    final cards = ref.watch(cardsProvider(widget.session));

    // Leaving during a call would leave checkout with an old list
    return PopScope(
      canPop: !_sending,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const TestModeNote(),
          cards.when(
            skipLoadingOnRefresh: !cards.hasError,
            loading: () => const SizedBox(height: 80, child: LoadingView()),
            error: (error, stack) => ErrorView(
              compact: true,
              error: error,
              onRetry: () => ref.invalidate(cardsProvider(widget.session)),
            ),
            data: (items) => items.isEmpty
                ? EmptyView(compact: true, message: t.noCards)
                : Material(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [for (final card in items) _row(card)],
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          BookingPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.cardDetail, style: boldStyle),
                const SizedBox(height: 8),
                AppTextField(
                  key: ValueKey(('number', _submits)),
                  label: t.cardNumber,
                  controller: _number,
                  enabled: !_sending,
                  sensitive: true,
                  prefixIcon: CupertinoIcons.creditcard,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9 ]')),
                    LengthLimitingTextInputFormatter(19),
                  ],
                  errorText: _numberWrong ? t.errorCardNumber : null,
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: t.cardExpiry,
                        controller: _expiry,
                        enabled: !_sending,
                        sensitive: true,
                        keyboardType: TextInputType.datetime,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp('[0-9/]')),
                          LengthLimitingTextInputFormatter(5),
                        ],
                        errorText: _expiryWrong
                            ? t.errorCardExpiryFormat
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppTextField(
                        key: ValueKey(('cvv', _submits)),
                        label: t.cardCvv,
                        controller: _cvv,
                        enabled: !_sending,
                        sensitive: true,
                        isPassword: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        errorText: _cvvWrong ? t.errorCardCvv : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(t.cardChargeHint, style: mutedStyle(context)),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    planErrorText(context, _error!),
                    style: TextStyle(color: colors.danger),
                  ),
                ],
                const SizedBox(height: 12),
                AppButton(label: t.addCard, loading: _sending, onPressed: _add),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(PaymentCard card) {
    final t = AppLocalizations.of(context);

    return ListTile(
      leading: const Icon(CupertinoIcons.creditcard),
      title: Text(card.label),
      subtitle: card.isDefault ? Text(t.defaultCard) : null,
      trailing: PopupMenuButton<String>(
        icon: const Icon(CupertinoIcons.ellipsis_vertical),
        tooltip: t.cardOptions,
        enabled: !_sending,
        onSelected: (value) => value == 'delete'
            ? _delete(card)
            : _run(() => ref.read(cardRepositoryProvider).setDefault(card.id)),
        itemBuilder: (context) => [
          if (!card.isDefault)
            PopupMenuItem(value: 'default', child: Text(t.setDefault)),
          PopupMenuItem(value: 'delete', child: Text(t.delete)),
        ],
      ),
    );
  }
}
