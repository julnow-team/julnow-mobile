import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/my_listing.dart';
import '../data/owner_listing.dart';
import '../data/owner_listing_repository.dart';

class MyListingsState {
  const MyListingsState({
    required this.items,
    required this.page,
    required this.totalPages,
    this.loadingMore = false,
    this.moreError,
  });

  final List<MyListing> items;
  final int page; // last page loaded
  final int totalPages;
  final bool loadingMore;
  final Object? moreError; // the next page failed, the cards stay

  bool get hasMore => page + 1 < totalPages;
}

// One own listing, loaded for the edit form
final ownListingProvider = FutureProvider.autoDispose.family<OwnerListing, int>(
  (ref, id) => ref.watch(ownerListingRepositoryProvider).getOne(id),
);

// Keyed by the access token, so another login never sees these listings
typedef MyListingsKey = ({String session, String? status});

final myListingsProvider = AsyncNotifierProvider.autoDispose
    .family<MyListings, MyListingsState, MyListingsKey>(MyListings.new);

class MyListings extends AsyncNotifier<MyListingsState> {
  MyListings(this.key);

  final MyListingsKey key;

  @override
  Future<MyListingsState> build() async {
    final result = await ref
        .watch(ownerListingRepositoryProvider)
        .getMine(status: key.status);
    return MyListingsState(
      items: result.items,
      page: result.page,
      totalPages: result.totalPages,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (state.isLoading || current == null) return;
    if (current.loadingMore || !current.hasMore) return;

    final loading = MyListingsState(
      items: current.items,
      page: current.page,
      totalPages: current.totalPages,
      loadingMore: true,
    );
    state = AsyncData(loading);

    MyListingsState next;
    try {
      final result = await ref
          .read(ownerListingRepositoryProvider)
          .getMine(status: key.status, page: current.page + 1);
      // A new listing pushes the old ones down, so skip ids we already have
      final ids = {for (final item in current.items) item.id};
      next = MyListingsState(
        items: [
          ...current.items,
          ...result.items.where((item) => !ids.contains(item.id)),
        ],
        page: result.page,
        totalPages: result.totalPages,
      );
    } catch (error) {
      next = MyListingsState(
        items: current.items,
        page: current.page,
        totalPages: current.totalPages,
        moreError: error,
      );
    }
    // Dropped when the list was closed or refreshed while we waited
    if (!ref.mounted || state.isLoading || !identical(state.value, loading)) {
      return;
    }
    state = AsyncData(next);
  }
}
