import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../booking/data/booking_dates.dart';
import '../../listing/presentation/listing_card.dart';
import '../data/my_listing.dart';
import 'listing_status_text.dart';

// Own listing: the card with its status, and why it is not live
class MyPropertyCard extends StatelessWidget {
  const MyPropertyCard({super.key, required this.item, required this.onEdit});

  final MyListing item;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final reason = item.statusReason;
    // Paused with no PAUSE log: the system did it for late payment
    final latePayment = item.status == 'PAUSED' && reason == null;

    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListingCard(
            showHeart: false,
            listing: item.listing,
            badge: _StatusBadge(status: item.status),
          ),
          if (reason != null)
            NoteBanner(
              color: item.status == 'REJECTED'
                  ? context.colors.danger
                  : context.colors.warning,
              title: t.moderationReason(
                showDate(phnomPenhToday(reason.createdAt)),
              ),
              text: reason.reason,
            ),
          if (latePayment)
            NoteBanner(color: context.colors.warning, title: t.pausedCheckPlan),
          if (canEditListing(item.status))
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: FilledButton(
                  onPressed: onEdit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(80, 40),
                  ),
                  child: Text(t.edit),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: listingStatusColor(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          listingStatusText(AppLocalizations.of(context), status),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// Also shown above the edit form
class NoteBanner extends StatelessWidget {
  const NoteBanner({
    super.key,
    required this.color,
    required this.title,
    this.text,
  });

  final Color color;
  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(CupertinoIcons.info_circle, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (text != null)
                  Text(
                    text!,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
