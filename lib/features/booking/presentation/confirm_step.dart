import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/coming_soon.dart';
import '../data/booking.dart';
import '../data/booking_dates.dart';
import '../data/booking_price.dart';
import 'booking_text.dart';
import 'booking_widgets.dart';

// Step 3: check everything. Pay at property is the only method that works.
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
                icon: CupertinoIcons.calendar_today,
                title: t.dates,
                text:
                    '${showDate(request.startDate)} → ${showDate(request.endDate)}',
                onTap: onEditDates,
              ),
              _Row(
                icon: CupertinoIcons.person_2,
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
            icon: CupertinoIcons.person_crop_circle,
            title: request.guestName,
            text: contact,
            onTap: onEditGuest,
          ),
        ),
        const SizedBox(height: 12),
        Text(t.paymentMethod, style: boldStyle),
        const SizedBox(height: 8),
        BookingPanel(
          child: Column(
            children: [
              _Row(
                icon: CupertinoIcons.money_dollar,
                title: t.payAtProperty,
                text: t.payAtPropertyHint,
                selected: true,
              ),
              // No API for these, they never change the booking
              for (final (icon, title) in [
                (CupertinoIcons.creditcard, t.cardPayment),
                (Icons.account_balance_outlined, 'ABA Pay'),
                (CupertinoIcons.qrcode, 'KHQR'),
              ])
                _Row(
                  icon: icon,
                  title: title,
                  text: '',
                  onTap: () => showComingSoon(context, icon: icon),
                ),
            ],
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
    this.selected = false,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback? onTap; // null = nothing to change
  final bool selected;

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
            if (onTap != null) const Icon(CupertinoIcons.chevron_right),
            if (selected)
              Icon(
                CupertinoIcons.checkmark_circle_fill,
                color: context.colors.accent,
              ),
          ],
        ),
      ),
    );
  }
}
