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
import '../data/booking.dart';
import '../data/booking_dates.dart';
import 'booking_screen.dart';
import 'booking_text.dart';
import 'booking_widgets.dart';
import 'bookings_provider.dart';
import 'sign_in_view.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final token = ref.watch(sessionProvider).value;

    Widget page(Widget body) => Scaffold(
      appBar: AppBar(title: Text(t.booking), centerTitle: true),
      body: body,
    );

    if (token == null) return page(const SignInView());

    final provider = bookingDetailProvider((session: token, id: id));
    final booking = ref.watch(provider);

    return page(
      booking.when(
        skipLoadingOnRefresh: !booking.hasError,
        loading: () => const LoadingView(),
        error: (error, stack) =>
            error is ApiException && error.statusCode == 404
            ? EmptyView(message: t.errorNotFound)
            : ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
        data: (data) => _Detail(booking: data, today: ref.watch(todayProvider)),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.booking, required this.today});

  final Booking booking;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final quantity = quantityText(
      t,
      booking.price.priceUnit,
      booking.price.quantity,
    );
    final guest = [
      guestsText(t, booking.adults, booking.children),
      booking.guestName,
      ?booking.guestEmail,
      ?booking.guestPhone,
    ].join('\n');
    // "You pay when you arrive" only makes sense before the stay
    final upcoming =
        !booking.isPast(today) &&
        (booking.status == 'PENDING' || booking.status == 'CONFIRMED');

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BookingPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BookingCode(bookingCode: booking.bookingCode),
                  Text(
                    bookingStatusText(t, booking, today),
                    style: boldStyle.copyWith(
                      color: bookingStatusColor(context, booking, today),
                    ),
                  ),
                  Divider(color: context.colors.border),
                  _Info(
                    icon: CupertinoIcons.bed_double,
                    label: t.listing,
                    value: booking.listingTitle,
                  ),
                  _Info(
                    icon: CupertinoIcons.calendar_today,
                    label: t.dates,
                    value:
                        '${showDate(booking.startDate)} - ${showDate(booking.endDate)} ($quantity)',
                  ),
                  _Info(
                    icon: CupertinoIcons.person_2,
                    label: t.guests,
                    value: guest,
                  ),
                  _Info(
                    icon: CupertinoIcons.money_dollar,
                    label: t.paymentMethod,
                    value: [
                      t.payAtProperty,
                      if (upcoming) t.payAtPropertyHint,
                    ].join('\n'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            BookingPanel(child: PriceBreakdown(price: booking.price)),
            const SizedBox(height: 16),
            const ReceiptButton(),
            const SizedBox(height: 8),
            AppButton(label: t.backToHome, onPressed: () => context.go('/')),
          ],
        ),
      ),
    );
  }
}

// Round icon, small label and the value under it
class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: context.colors.surface,
            child: Icon(icon, size: 22, color: context.colors.textPrimary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: mutedStyle(context)),
                Text(value, style: boldStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
