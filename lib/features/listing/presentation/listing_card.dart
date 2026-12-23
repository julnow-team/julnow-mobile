import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../data/listing.dart';
import 'listing_cover.dart';
import 'price_text.dart';

// Card from Figma (Home): cover, title and place, price on the right.
class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing, this.onTap, this.badge});

  final Listing listing;
  final VoidCallback? onTap;
  final Widget? badge; // on the photo, above the discount

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final area = listing.area;
    final place = area == null
        ? listing.province
        : '$area, ${listing.province}';
    final unit = priceUnitText(t, listing.priceUnit);
    final discount = discountText(
      t,
      listing.discountType,
      listing.discountValue,
    );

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
                    child: ListingCover(url: listing.coverUrl),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      ?badge,
                      if (discount != null) DiscountLabel(text: discount),
                    ],
                  ),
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
                        moneyText(listing.price),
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
