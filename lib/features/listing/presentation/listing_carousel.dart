import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../wishlist/presentation/heart_button.dart';
import '../data/listing.dart';
import 'listing_cover.dart';
import 'price_text.dart';

// Big photos with dots below, from Figma (Home, Featured properties)
class ListingCarousel extends StatefulWidget {
  const ListingCarousel({super.key, required this.items, required this.onTap});

  final List<Listing> items;
  final ValueChanged<Listing> onTap;

  @override
  State<ListingCarousel> createState() => _ListingCarouselState();
}

class _ListingCarouselState extends State<ListingCarousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    // The list can get shorter after a refresh
    final current = _index.clamp(0, items.length - 1);

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 428 / 236,
          child: PageView.builder(
            itemCount: items.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => _BigCard(
              listing: items[index],
              onTap: () => widget.onTap(items[index]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            for (var i = 0; i < items.length; i++)
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == current
                      ? context.colors.accent
                      : context.colors.cardBorder,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BigCard extends StatelessWidget {
  const _BigCard({required this.listing, required this.onTap});

  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final unit = priceUnitText(t, listing.priceUnit);
    final discount = discountText(
      t,
      listing.discountType,
      listing.discountValue,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ListingCover(url: listing.coverUrl),
          // Dark at the bottom, so the white text is readable on any photo
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54, Colors.black87],
                stops: [0.4, 0.75, 1],
              ),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 8,
            // Read by the tap area below
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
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
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              CupertinoIcons.placemark,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                listing.place,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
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
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        moneyText(listing.price),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (unit != null)
                        Text(
                          unit,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Semantics(
              button: true,
              label: [
                listing.title,
                listing.place,
                '${moneyText(listing.price)}${unit ?? ''}',
              ].join(', '),
              child: InkWell(onTap: onTap),
            ),
          ),
          if (discount != null)
            Positioned(top: 8, left: 8, child: DiscountLabel(text: discount)),
          Positioned(
            top: 8,
            right: 8,
            child: HeartButton(listingId: listing.id, size: 32),
          ),
        ],
      ),
    );
  }
}
