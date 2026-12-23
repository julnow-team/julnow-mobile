import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../listing/data/listing_detail.dart';
import 'booking_widgets.dart';

// Why the API would refuse a booking, null = can be booked
String? cannotBookReason(AppLocalizations t, ListingDetail listing) {
  if (listing.availability == 'OCCUPIED') return t.bookingOccupied;
  if (listing.priceUnit == 'HOUR') return t.bookingHourNotSupported;
  return null;
}

// "Book now" at the bottom of the listing detail
class BookNowBar extends StatelessWidget {
  const BookNowBar({super.key, required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final reason = cannotBookReason(t, listing);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reason != null) ...[
              Text(reason, textAlign: TextAlign.center, style: mutedStyle),
              const SizedBox(height: 6),
            ],
            AppButton(
              label: t.bookNow,
              onPressed: reason != null
                  ? null
                  : () => context.push('/listings/${listing.id}/book'),
            ),
          ],
        ),
      ),
    );
  }
}
