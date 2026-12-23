import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import 'listing_card.dart';
import 'listings_provider.dart';

// Filtered or searched view: one list, the next page loads at the end. A sliver.
class ListingList extends ConsumerWidget {
  const ListingList({super.key, required this.query});

  final ListingQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = listingFeedProvider(query);
    final feed = ref.watch(provider);

    return feed.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: !feed.hasError,
      loading: () => const SliverPadding(
        padding: EdgeInsets.all(32),
        sliver: SliverToBoxAdapter(child: LoadingView()),
      ),
      error: (error, stack) => SliverToBoxAdapter(
        child: ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
      ),
      data: (data) {
        if (data.items.isEmpty) {
          final t = AppLocalizations.of(context);
          return SliverToBoxAdapter(
            child: EmptyView(
              message: query.q == null ? t.listingsEmpty : t.searchEmpty,
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
          sliver: SliverList.builder(
            // One more row for the spinner or the next page error
            itemCount: data.items.length + 1,
            itemBuilder: (context, index) {
              if (index < data.items.length) {
                final listing = data.items[index];
                return Padding(
                  key: ValueKey(listing.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListingCard(
                    listing: listing,
                    onTap: () => context.push('/listings/${listing.id}'),
                  ),
                );
              }
              if (data.moreError != null) {
                return ErrorView(
                  error: data.moreError!,
                  compact: true,
                  onRetry: () => ref.read(provider.notifier).loadMore(),
                );
              }
              if (!data.hasMore) return const SizedBox.shrink();
              // The end is on screen. Load after this frame, not during build.
              if (!data.loadingMore) {
                Future.microtask(() {
                  if (context.mounted) {
                    ref.read(provider.notifier).loadMore();
                  }
                });
              }
              return const Padding(
                padding: EdgeInsets.all(16),
                child: LoadingView(),
              );
            },
          ),
        );
      },
    );
  }
}
