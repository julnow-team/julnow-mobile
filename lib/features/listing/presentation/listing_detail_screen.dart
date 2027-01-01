import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../booking/presentation/book_now_bar.dart';
import '../../category/presentation/categories_provider.dart';
import '../../wishlist/presentation/heart_button.dart';
import '../data/listing_detail.dart';
import 'listing_info.dart';
import 'listing_more.dart';
import 'listing_photos.dart';
import 'listings_provider.dart';
import 'price_text.dart';

// One screen for RENTAL, STAY and TRAVEL, the parts follow the data
class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listing = ref.watch(listingDetailProvider(id));

    return listing.when(
      skipLoadingOnRefresh: !listing.hasError,
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (error, stack) {
        // Removed or not public any more, trying again will not help
        final gone = error is ApiException && error.statusCode == 404;
        return Scaffold(
          appBar: AppBar(),
          body: gone
              ? EmptyView(message: AppLocalizations.of(context).detailGone)
              : ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(listingDetailProvider(id)),
                ),
        );
      },
      data: (data) => Scaffold(
        body: _Detail(listing: data),
        bottomNavigationBar: BookNowBar(listing: data),
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.listing});

  final ListingDetail listing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final typeName = ref
        .watch(categoriesProvider)
        .value
        ?.expand((c) => c.subcategories)
        .where((s) => s.code == listing.subcategory)
        .firstOrNull
        ?.name;

    final vehicle = listing.vehicle;
    final model = [
      [vehicle?.make, vehicle?.model].nonNulls.join(' '),
      vehicle?.year?.toString() ?? '',
    ].where((part) => part.isNotEmpty).join(' - ');
    final place = [
      listing.address,
      listing.area,
      listing.province,
    ].nonNulls.where((part) => part.isNotEmpty).join(', ');
    final unit = priceUnitText(t, listing.priceUnit);
    final discount = discountText(
      t,
      listing.discountType,
      listing.discountValue,
    );
    final occupied = listing.availability == 'OCCUPIED';
    final rating = listing.ratingAvg;
    final description = listing.description;

    return _TopBar(
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HeartButton(listingId: listing.id),
          const SizedBox(width: 8),
          const ListingMenuButton(),
        ],
      ),
      child: ListView(
        padding: EdgeInsets.only(
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          ListingPhotos(urls: listing.photos),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  listing.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (model.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    t.vehicleModel(model),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(CupertinoIcons.placemark, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(place, style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                if (rating != null && listing.ratingCount > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.star_fill,
                        size: 16,
                        color: context.colors.warning,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${NumberFormat('0.0', 'en_US').format(rating)} (${listing.ratingCount})',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: moneyText(listing.price),
                        style: TextStyle(
                          color: context.colors.price,
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                        ),
                        children: [
                          if (unit != null)
                            TextSpan(
                              text: ' $unit',
                              style: TextStyle(
                                color: context.colors.textMuted,
                                fontSize: 20,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (discount != null) DiscountLabel(text: discount),
                  ],
                ),
                if (listing.property case final property?)
                  ListingStats(property: property),
                const ListingTabs(),
                // Vehicles show it as in Figma, others only when taken
                if (vehicle != null || occupied)
                  _Availability(occupied: occupied),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    t.detailAbout,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(description, style: const TextStyle(fontSize: 13)),
                ],
                ListingKeyInfo(listing: listing, typeName: typeName),
                const ListingOwnerRow(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Back, heart and menu float on the photos, a solid bar comes once they scroll away
class _TopBar extends StatefulWidget {
  const _TopBar({required this.action, required this.child});

  final Widget action; // top right
  final Widget child;

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  bool _solid = false;

  @override
  Widget build(BuildContext context) {
    // Status bar, then the 48px button with 8px around it
    final height = MediaQuery.paddingOf(context).top + 64;
    final photoHeight =
        MediaQuery.sizeOf(context).width / ListingPhotos.aspectRatio;

    return Stack(
      children: [
        NotificationListener<ScrollUpdateNotification>(
          onNotification: (scroll) {
            // Depth 0 is the page, not the photo swiper
            if (scroll.depth == 0) {
              final solid = scroll.metrics.pixels >= photoHeight - height;
              if (solid != _solid) setState(() => _solid = solid);
            }
            return false;
          },
          child: widget.child,
        ),
        if (_solid)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: height,
            child: ColoredBox(color: context.colors.background),
          ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: BackButton(
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  context.colors.background.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: widget.action,
            ),
          ),
        ),
      ],
    );
  }
}

class _Availability extends StatelessWidget {
  const _Availability({required this.occupied});

  final bool occupied;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: occupied ? context.colors.surface : AppColors.primary,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          // White on purple in both themes
          Icon(CupertinoIcons.calendar, color: occupied ? null : Colors.white),
          const SizedBox(width: 12),
          Text(
            occupied ? t.statusOccupied : t.statusAvailable,
            style: TextStyle(color: occupied ? null : Colors.white),
          ),
        ],
      ),
    );
  }
}
