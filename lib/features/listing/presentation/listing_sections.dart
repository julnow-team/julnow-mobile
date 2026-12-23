import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../category/presentation/categories_provider.dart';
import 'listing_card.dart';
import 'listings_provider.dart';

// All view: a title and the newest cards of each category. It is a sliver.
class ListingSections extends ConsumerWidget {
  const ListingSections({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(homeSectionsProvider);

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
      data: (items) {
        if (items.isEmpty) {
          return SliverToBoxAdapter(
            child: EmptyView(
              message: AppLocalizations.of(context).listingsEmpty,
            ),
          );
        }
        final children = [
          for (final section in items) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 6),
              child: Text(
                section.category.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final listing in section.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ListingCard(
                  listing: listing,
                  onTap: () => context.push('/listings/${listing.id}'),
                ),
              ),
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
