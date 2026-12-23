import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../data/booking.dart';
import '../data/booking_dates.dart';
import 'booking_text.dart';
import 'booking_widgets.dart';

// Booking confirmed. Every amount here comes from the API answer.
class ConfirmedView extends StatelessWidget {
  const ConfirmedView({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final code = '#${booking.bookingCode}';
    final quantity = quantityText(
      t,
      booking.price.priceUnit,
      booking.price.quantity,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.check_circle_outline,
          size: 96,
          color: AppColors.success,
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
          style: mutedStyle,
        ),
        const SizedBox(height: 16),
        BookingPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.bookingId, style: mutedStyle),
              Row(
                children: [
                  Text(code, style: headingStyle),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    tooltip: t.copy,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(t.copied)));
                    },
                  ),
                ],
              ),
              const Divider(color: AppColors.border),
              Text(booking.listingTitle, style: boldStyle),
              const SizedBox(height: 4),
              Text(
                '${showDate(booking.startDate)} → ${showDate(booking.endDate)} ($quantity)',
              ),
              Text(guestsText(t, booking.adults, booking.children)),
              const SizedBox(height: 12),
              PriceBreakdown(price: booking.price),
              Text(t.payAtPropertyHint, style: mutedStyle),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppButton(label: t.backToHome, onPressed: () => context.go('/')),
      ],
    );
  }
}
