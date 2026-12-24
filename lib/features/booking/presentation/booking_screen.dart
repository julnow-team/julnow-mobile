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
import '../../listing/data/listing_detail.dart';
import '../../listing/presentation/listings_provider.dart';
import '../data/booking.dart';
import '../data/booking_dates.dart';
import '../data/booking_price.dart';
import '../data/booking_repository.dart';
import 'book_now_bar.dart';
import 'booking_text.dart';
import 'booking_widgets.dart';
import 'bookings_provider.dart';
import 'confirm_step.dart';
import 'confirmed_view.dart';
import 'date_step.dart';
import 'guest_step.dart';

final todayProvider = Provider.autoDispose<DateTime>((ref) => phnomPenhToday());

class BookingScreen extends ConsumerWidget {
  const BookingScreen({super.key, required this.listingId});

  final int listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final listing = ref.watch(listingDetailProvider(listingId));

    Widget page(Widget body) => Scaffold(
      appBar: AppBar(title: Text(t.booking), centerTitle: true),
      body: body,
    );

    return listing.when(
      skipLoadingOnRefresh: !listing.hasError,
      loading: () => page(const LoadingView()),
      error: (error, stack) => page(
        error is ApiException && error.statusCode == 404
            ? EmptyView(message: t.detailGone)
            : ErrorView(
                error: error,
                onRetry: () => ref.invalidate(listingDetailProvider(listingId)),
              ),
      ),
      data: (data) {
        final refused = cannotBookReason(t, data);
        return refused == null
            ? _BookingSteps(listing: data)
            : page(EmptyView(message: refused));
      },
    );
  }
}

// Keeps the form while the user moves between the steps
class _BookingSteps extends ConsumerStatefulWidget {
  const _BookingSteps({required this.listing});

  final ListingDetail listing;

  @override
  ConsumerState<_BookingSteps> createState() => _BookingStepsState();
}

class _BookingStepsState extends ConsumerState<_BookingSteps> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  int _step = 0;
  DateTime? _start;
  DateTime? _pickedEnd;
  int _months = 1;
  int _adults = 1;
  int _children = 0;
  bool _showErrors = false;
  bool _sending = false;
  Object? _error;
  Booking? _booking;

  bool get _monthly => widget.listing.priceUnit == 'MONTH';

  DateTime? get _end {
    final start = _start;
    if (!_monthly || start == null) return _pickedEnd;
    return addMonths(start, _months);
  }

  // Sending again could make a second booking
  bool get _noAnswer {
    final error = _error;
    if (error == null) return false;
    return error is! ApiException || error.code == BookingRepository.noAnswer;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) {
    setState(() {
      change();
      _error = null;
    });
  }

  void _goTo(int step) => _change(() => _step = step);

  // This screen can be opened as a guest, the next steps can not
  Future<void> _leaveDates() async {
    if (!ref.read(loggedInProvider) && !await askLogin(context)) return;
    if (mounted) _goTo(1);
  }

  void _setStart(DateTime date) {
    _change(() {
      _start = date;
      final end = _pickedEnd;
      if (end != null &&
          (!end.isAfter(date) || end.isAfter(addDays(date, maxBookingDays)))) {
        _pickedEnd = null;
      }
    });
  }

  void _nextFromGuest() {
    final t = AppLocalizations.of(context);
    final valid =
        guestNameError(t, _name.text) == null &&
        guestEmailError(t, _email.text) == null &&
        guestPhoneError(t, _phone.text) == null;
    if (valid) {
      FocusScope.of(context).unfocus();
      _goTo(2);
    } else {
      setState(() => _showErrors = true);
    }
  }

  BookingRequest _request() {
    String? optional(TextEditingController field) {
      final value = field.text.trim();
      return value.isEmpty ? null : value;
    }

    return BookingRequest(
      listingId: widget.listing.id,
      startDate: _start!,
      endDate: _end!,
      adults: _adults,
      children: _children,
      guestName: _name.text.trim(),
      guestEmail: optional(_email),
      guestPhone: optional(_phone),
    );
  }

  BookingPrice _price() {
    final listing = widget.listing;
    final quantity = _monthly ? _months : _end!.difference(_start!).inDays;
    return previewPrice(
      price: listing.price,
      priceUnit: listing.priceUnit,
      quantity: quantity,
      discountType: listing.discountType,
      discountValue: listing.discountValue,
      feeType: listing.feeType,
      feeValue: listing.feeValue,
    );
  }

  // The list loads again, so a booking made just now is in it
  void _openMyBookings() {
    ref.invalidate(myBookingsProvider);
    context.go('/bookings');
  }

  bool _isExpired(Object? error) =>
      error is ApiException && error.code == 'UNAUTHORIZED';

  Future<void> _confirm() async {
    // Set before the first await, so a double tap sends once
    if (_sending) return;
    // The session ended. After login the user taps Confirm again.
    if (!ref.read(loggedInProvider)) {
      await askLogin(context);
      return;
    }
    _sending = true;
    setState(() => _error = null);
    try {
      final booking = await ref
          .read(bookingRepositoryProvider)
          .create(_request());
      if (!mounted) return;
      ref.invalidate(myBookingsProvider);
      setState(() => _booking = booking);
    } catch (error) {
      if (!mounted) return;
      ref.invalidate(myBookingsProvider);
      setState(() {
        _error = error;
        // The user picks other dates, the rest of the form stays
        if (error is ApiException && error.code == 'DATES_NOT_AVAILABLE') {
          _step = 0;
        }
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final booking = _booking;
    final done = booking != null;
    // "Please log in again" is old news once the user is back
    final loggedIn = ref.watch(loggedInProvider);
    final error = loggedIn && _isExpired(_error) ? null : _error;
    final errorBox = error == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              bookingErrorText(context, error),
              style: TextStyle(color: context.colors.danger),
            ),
          );
    final ready = _start != null && _end != null;

    return PopScope(
      // Back goes one step up, and not at all while sending
      canPop: _step == 0 && !_sending && !done,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _sending) return;
        if (done) {
          context.go('/');
        } else {
          _goTo(_step - 1);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(t.booking), centerTitle: true),
        body: SafeArea(
          child: SingleChildScrollView(
            // Each step starts at the top
            key: ValueKey((_step, done)),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BookingProgress(current: done ? 4 : _step),
                const SizedBox(height: 12),
                if (done)
                  ConfirmedView(booking: booking, onMyBookings: _openMyBookings)
                else ...[
                  BookingListingCard(listing: widget.listing),
                  const SizedBox(height: 12),
                  ...switch (_step) {
                    0 => [
                      ?errorBox,
                      DateStep(
                        priceUnit: widget.listing.priceUnit,
                        today: ref.watch(todayProvider),
                        start: _start,
                        end: _end,
                        months: _months,
                        adults: _adults,
                        children: _children,
                        maxGuests: widget.listing.maxGuests,
                        onStart: _setStart,
                        onEnd: (date) => _change(() => _pickedEnd = date),
                        onMonths: (value) => _change(() => _months = value),
                        onGuests: (adults, children) => _change(() {
                          _adults = adults;
                          _children = children;
                        }),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: t.next,
                        onPressed: ready ? _leaveDates : null,
                      ),
                    ],
                    1 => [
                      GuestStep(
                        name: _name,
                        email: _email,
                        phone: _phone,
                        showErrors: _showErrors,
                        onChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      AppButton(label: t.next, onPressed: _nextFromGuest),
                    ],
                    _ => [
                      ConfirmStep(
                        request: _request(),
                        price: _price(),
                        onEditDates: _sending ? null : () => _goTo(0),
                        onEditGuest: _sending ? null : () => _goTo(1),
                      ),
                      const SizedBox(height: 16),
                      ?errorBox,
                      AppButton(
                        label: t.confirmBooking,
                        loading: _sending,
                        onPressed: _noAnswer ? null : _confirm,
                      ),
                      if (_noAnswer) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _openMyBookings,
                          child: Text(t.myBookings),
                        ),
                        TextButton(
                          onPressed: () => context.go('/'),
                          child: Text(t.backToHome),
                        ),
                      ],
                    ],
                  },
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
