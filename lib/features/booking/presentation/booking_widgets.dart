import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/coming_soon.dart';
import '../../listing/data/listing_detail.dart';
import '../../listing/presentation/listing_cover.dart';
import '../../listing/presentation/price_text.dart';
import '../data/booking_price.dart';
import 'booking_text.dart';

const headingStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);
const boldStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w700);
TextStyle mutedStyle(BuildContext context) =>
    TextStyle(fontSize: 12, color: context.colors.textSecondary);

// The dark box used on every booking step
class BookingPanel extends StatelessWidget {
  const BookingPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(17),
      ),
      child: child,
    );
  }
}

// "Booking ID" with the code and a copy button
class BookingCode extends StatelessWidget {
  const BookingCode({super.key, required this.bookingCode});

  final String bookingCode; // without the #

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final code = '#$bookingCode';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.bookingId, style: mutedStyle(context)),
        Row(
          children: [
            Text(code, style: headingStyle),
            IconButton(
              icon: const Icon(CupertinoIcons.square_on_square, size: 18),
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
      ],
    );
  }
}

// "Booking Status" bar. The steps before [current] are ticked.
class BookingProgress extends StatelessWidget {
  const BookingProgress({super.key, required this.current});

  final int current; // 4 = all done

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final labels = [
      t.bookingStepDates,
      t.bookingStepGuest,
      t.bookingStepConfirm,
      t.bookingStepFinish,
    ];

    // The line into a dot is purple once that step is reached
    Widget line(bool visible, bool reached) => Expanded(
      child: Container(
        height: 6,
        color: !visible
            ? Colors.transparent
            : (reached ? AppColors.primary : context.colors.textSecondary),
      ),
    );

    return BookingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.bookingStatus, style: boldStyle),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, label) in labels.indexed)
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          line(index > 0, index <= current),
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: index <= current
                                ? AppColors.primary
                                : context.colors.textSecondary,
                            child: index < current
                                ? const Icon(
                                    CupertinoIcons.checkmark,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          line(index < labels.length - 1, index < current),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: context.colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// Small listing card on top of the steps
class BookingListingCard extends StatelessWidget {
  const BookingListingCard({super.key, required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final place = [listing.area, listing.province].nonNulls.join(', ');
    final property = listing.property;
    final facts = [
      if (property?.bedrooms case final count?) t.bedCount(count),
      if (property?.bathrooms case final count?) t.bathCount(count),
      if (property?.sizeM2 case final size?)
        '${NumberFormat('0.##', 'en_US').format(size)} m²',
    ].join(' · ');
    final rating = listing.ratingAvg;
    final unit = priceUnitText(t, listing.priceUnit);

    return BookingPanel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox(
              width: 91,
              height: 86,
              child: ListingCover(url: listing.photos.firstOrNull),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listing.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(place, style: mutedStyle(context)),
                if (facts.isNotEmpty) Text(facts, style: mutedStyle(context)),
                if (rating != null && listing.ratingCount > 0)
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.star_fill,
                        size: 14,
                        color: context.colors.warning,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${NumberFormat('0.0', 'en_US').format(rating)} (${listing.ratingCount})',
                        style: mutedStyle(context),
                      ),
                    ],
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${moneyText(listing.price)} ${unit ?? ''}',
                    style: boldStyle.copyWith(color: context.colors.price),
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

// Minus and plus box for guests and months
class BookingCounter extends StatelessWidget {
  const BookingCounter({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: mutedStyle(context)),
        const SizedBox(height: 4),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(CupertinoIcons.minus),
                tooltip: t.decrease(label),
                onPressed: value > min ? () => onChanged(value - 1) : null,
              ),
              Expanded(
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              IconButton(
                icon: const Icon(CupertinoIcons.plus),
                tooltip: t.increase(label),
                onPressed: value < max ? () => onChanged(value + 1) : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Label on the left, value on the right
class BookingLine extends StatelessWidget {
  const BookingLine({
    super.key,
    required this.label,
    required this.value,
    this.style = const TextStyle(fontSize: 12),
  });

  final String label;
  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 8),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class PriceBreakdown extends StatelessWidget {
  const PriceBreakdown({super.key, required this.price});

  final BookingPrice price;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final total = boldStyle.copyWith(fontSize: 24, color: context.colors.price);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.priceBreakdown, style: boldStyle),
        BookingLine(
          label:
              '${centsText(price.unitPrice)} x ${quantityText(t, price.priceUnit, price.quantity)}',
          value: centsText(price.subtotal),
        ),
        BookingLine(label: t.taxesFees, value: centsText(price.fees)),
        BookingLine(
          label: t.discount,
          value: price.discount > 0
              ? '-${centsText(price.discount)}'
              : centsText(0),
        ),
        Divider(color: context.colors.border),
        BookingLine(
          label: t.total,
          value: centsText(price.total),
          style: total,
        ),
      ],
    );
  }
}

class ReceiptButton extends StatelessWidget {
  const ReceiptButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => showComingSoon(context, icon: CupertinoIcons.doc_text),
      icon: const Icon(CupertinoIcons.arrow_down_to_line),
      label: Text(AppLocalizations.of(context).downloadReceipt),
      style: FilledButton.styleFrom(
        backgroundColor: context.colors.card,
        foregroundColor: context.colors.textPrimary,
        minimumSize: const Size.fromHeight(48),
      ),
    );
  }
}
