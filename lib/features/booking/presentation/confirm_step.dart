import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../data/booking.dart';
import '../data/booking_dates.dart';
import '../data/booking_price.dart';
import 'booking_text.dart';
import 'booking_widgets.dart';

// Step 3: check everything. Only Pay at property for now.
class ConfirmStep extends StatelessWidget {
  const ConfirmStep({
    super.key,
    required this.request,
    required this.price,
    required this.onEditDates,
    required this.onEditGuest,
  });

  final BookingRequest request;
  final BookingPrice price;
  final VoidCallback? onEditDates;
  final VoidCallback? onEditGuest;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final contact = [
      request.guestEmail,
      request.guestPhone,
    ].nonNulls.join('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BookingPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Row(
                icon: Icons.calendar_today_outlined,
                title: t.dates,
                text:
                    '${showDate(request.startDate)} → ${showDate(request.endDate)}',
                onTap: onEditDates,
              ),
              _Row(
                icon: Icons.group_outlined,
                title: t.guests,
                text: guestsText(t, request.adults, request.children),
                onTap: onEditDates,
              ),
              const Divider(),
              PriceBreakdown(price: price),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BookingPanel(
          child: _Row(
            icon: Icons.account_circle_outlined,
            title: request.guestName,
            text: contact,
            onTap: onEditGuest,
          ),
        ),
        const SizedBox(height: 12),
        Text(t.paymentMethod, style: boldStyle),
        const SizedBox(height: 8),
        BookingPanel(
          child: _Row(
            icon: Icons.payments_outlined,
            title: t.payAtProperty,
            text: t.payAtPropertyHint,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.text,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback? onTap; // null = nothing to change

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: boldStyle),
                  if (text.isNotEmpty) Text(text, style: mutedStyle(context)),
                ],
              ),
            ),
            if (onTap != null) const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
