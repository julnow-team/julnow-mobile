import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../category/presentation/categories_provider.dart';
import '../../home/presentation/province_provider.dart';
import '../data/listing.dart';
import 'listing_card.dart';
import 'listing_carousel.dart';
import 'listings_provider.dart';

// All view: featured, near you, then the newest cards of each category.
// It is a sliver.
class ListingSections extends ConsumerWidget {
  const ListingSections({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final sections = ref.watch(homeSectionsProvider);
    final province = ref.watch(homeProvinceProvider);

    return sections.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: !sections.hasError,
      loading: () => const SliverPadding(
        padding: EdgeInsets.all(32),
        sliver: SliverToBoxAdapter(child: LoadingView()),
      ),
      error: (error, stack) => SliverToBoxAdapter(
        child: ErrorView(
          error: error,
          onRetry: () {
            if (ref.read(categoriesProvider).hasError) {
              ref.invalidate(categoriesProvider);
            }
            ref.invalidate(homeSectionsProvider);
          },
        ),
      ),
      data: (home) {
        if (home.sections.isEmpty) {
          return SliverToBoxAdapter(child: EmptyView(message: t.listingsEmpty));
        }
        final featured = home.latest
            .where((l) => l.isFeatured)
            .take(10)
            .toList();
        // Nothing is featured until the backend sends it
        final top = featured.isNotEmpty
            ? featured
            : home.latest.where((l) => l.category != 'TRAVEL').take(5).toList();
        final near = home.latest
            .where((l) => sameProvince(l.province, province))
            .take(3);

        void open(Listing listing) => context.push('/listings/${listing.id}');

        Widget card(Listing listing) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ListingCard(listing: listing, onTap: () => open(listing)),
        );

        final children = [
          if (top.isNotEmpty) ...[
            _Title(
              featured.isNotEmpty ? t.featuredProperties : t.newestProperties,
            ),
            ListingCarousel(items: top, onTap: open),
          ],
          _Title(t.nearYou),
          if (near.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                t.nearYouEmpty(province),
                style: TextStyle(color: context.colors.textMuted),
              ),
            )
          else
            ...near.map(card),
          for (final section in home.sections) ...[
            _Title(section.category.name),
            ...section.items.map(card),
          ],
        ];
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          sliver: SliverList.list(children: children),
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          color: context.colors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
