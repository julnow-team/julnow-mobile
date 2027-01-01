import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_button.dart';
import '../data/booking.dart';
import '../data/booking_dates.dart';
import 'booking_text.dart';
import 'booking_widgets.dart';

// Booking confirmed. Every amount here comes from the API answer.
class ConfirmedView extends StatelessWidget {
  const ConfirmedView({
    super.key,
    required this.booking,
    required this.onMyBookings,
  });

  final Booking booking;
  final VoidCallback onMyBookings;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final quantity = quantityText(
      t,
      booking.price.priceUnit,
      booking.price.quantity,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          CupertinoIcons.checkmark_circle,
          size: 96,
          color: context.colors.success,
        ),
        const SizedBox(height: 8),
        Text(
          t.bookingConfirmed,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        ),
        Text(
          t.bookingConfirmedHint,
          textAlign: TextAlign.center,
          style: mutedStyle(context),
        ),
        const SizedBox(height: 16),
        BookingPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BookingCode(bookingCode: booking.bookingCode),
              Divider(color: context.colors.border),
              Text(booking.listingTitle, style: boldStyle),
              const SizedBox(height: 4),
              Text(
                '${showDate(booking.startDate)} → ${showDate(booking.endDate)} ($quantity)',
              ),
              Text(guestsText(t, booking.adults, booking.children)),
              const SizedBox(height: 12),
              PriceBreakdown(price: booking.price),
              Text(t.payAtPropertyHint, style: mutedStyle(context)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppButton(label: t.myBookings, onPressed: onMyBookings),
        const SizedBox(height: 8),
        const ReceiptButton(),
        const SizedBox(height: 8),
        TextButton(onPressed: () => context.go('/'), child: Text(t.backToHome)),
      ],
    );
  }
}
