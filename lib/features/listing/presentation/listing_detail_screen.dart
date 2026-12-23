import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../booking/presentation/book_now_bar.dart';
import '../../category/presentation/categories_provider.dart';
import '../data/listing_detail.dart';
import 'listing_info.dart';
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

    return Stack(
      children: [
        ListView(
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
                      const Icon(Icons.location_on_outlined, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          place,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  if (rating != null && listing.ratingCount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: AppColors.warning,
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
                          style: const TextStyle(
                            color: AppColors.price,
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                          ),
                          children: [
                            if (unit != null)
                              TextSpan(
                                text: ' $unit',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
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
                ],
              ),
            ),
          ],
        ),
        // Stays on top of the photos while scrolling
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: BackButton(
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  AppColors.background.withValues(alpha: 0.7),
                ),
              ),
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
        color: occupied ? AppColors.surface : AppColors.primary,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_outlined),
          const SizedBox(width: 12),
          Text(occupied ? t.statusOccupied : t.statusAvailable),
        ],
      ),
    );
  }
}
