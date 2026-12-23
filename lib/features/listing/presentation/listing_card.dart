import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../data/listing.dart';

// Card from Figma (Home): cover, title and place, price on the right.
class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing, this.onTap});

  final Listing listing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final area = listing.area;
    final place = area == null
        ? listing.province
        : '$area, ${listing.province}';
    final unit = switch (listing.priceUnit) {
      'MONTH' => t.priceMonth,
      'NIGHT' => t.priceNight,
      'DAY' => t.priceDay,
      'HOUR' => t.priceHour,
      _ => null,
    };
    // Only a label: the price is shown as sent, the app calculates no money
    final discount = listing.discountValue <= 0
        ? null
        : switch (listing.discountType) {
            'PERCENT' =>
              '-${NumberFormat('0.##', 'en_US').format(listing.discountValue)}%',
            'AMOUNT' => t.discountAmount(_money(listing.discountValue)),
            _ => null,
          };

    return Material(
      color: AppColors.listingCard,
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: AspectRatio(
                    aspectRatio: 428 / 183,
                    child: _Cover(url: listing.coverUrl),
                  ),
                ),
                if (discount != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _DiscountLabel(text: discount),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                place,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _money(listing.price),
                        style: const TextStyle(
                          color: AppColors.price,
                          fontSize: 13,
                        ),
                      ),
                      if (unit != null)
                        Text(
                          unit,
                          style: const TextStyle(
                            color: AppColors.price,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// "$250", or "$12.50" when there are cents. Same in both languages.
String _money(double value) {
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: value == value.roundToDouble() ? 0 : 2,
  ).format(value);
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.surface,
      child: Icon(Icons.image_outlined, size: 40, color: AppColors.textMuted),
    );
    if (url == null) return placeholder;

    return LayoutBuilder(
      builder: (context, constraints) => Image.network(
        url!,
        fit: BoxFit.cover,
        // Decode at screen size so large photos don't fill the memory
        cacheWidth:
            (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                .round(),
        frameBuilder: (context, child, frame, sync) =>
            sync || frame != null ? child : placeholder,
        errorBuilder: (context, error, stack) => placeholder,
      ),
    );
  }
}

class _DiscountLabel extends StatelessWidget {
  const _DiscountLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
