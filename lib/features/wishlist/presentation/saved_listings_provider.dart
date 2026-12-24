import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../listing/data/listing.dart';
import '../data/wishlist_repository.dart';
import 'wishlist_provider.dart';

// Keyed by the access token, so another login never sees this list
typedef SavedQuery = ({String session, String? category});

class SavedListState {
  const SavedListState({
    required this.items,
    required this.page,
    required this.totalPages,
    this.loadingMore = false,
    this.moreError,
  });

  final List<Listing> items; // removed ones too, the screen hides them
  final int page; // last page loaded
  final int totalPages;
  final bool loadingMore;
  final Object? moreError; // the next page failed, the cards stay

  bool get hasMore => page + 1 < totalPages;
}

final savedListingsProvider = AsyncNotifierProvider.autoDispose
    .family<SavedListings, SavedListState, SavedQuery>(SavedListings.new);

class SavedListings extends AsyncNotifier<SavedListState> {
  SavedListings(this.query);

  static const pageSize = 10;

  final SavedQuery query;

  @override
  Future<SavedListState> build() async {
    // A new save is not in the list yet
    ref.watch(wishlistProvider.select((s) => s.saves));
    // The hearts of this list need the ids, ask again if that load failed
    ref.read(wishlistProvider.notifier).loadIfFailed();
    final result = await _getPage(0);
    return SavedListState(
      items: result.items,
      page: result.page,
      totalPages: result.totalPages,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (state.isLoading || current == null) return;
    if (current.loadingMore || !current.hasMore) return;

    final loading = SavedListState(
      items: current.items,
      page: current.page,
      totalPages: current.totalPages,
      loadingMore: true,
    );
    state = AsyncData(loading);

    // Removed listings move the next ones up on the server, so the page to
    // ask for comes from the cards that are left
    final removed = ref.read(wishlistProvider).removed;
    final kept = current.items.where((item) => !removed.contains(item.id));
    var page = kept.length ~/ pageSize;
    final ids = {for (final item in current.items) item.id};

    SavedListState next;
    try {
      while (true) {
        final result = await _getPage(page);
        final fresh = [...result.items.where((item) => !ids.contains(item.id))];
        // A page we already have, go on to the next one
        if (fresh.isEmpty && result.page + 1 < result.totalPages) {
          page = result.page + 1;
          continue;
        }
        next = SavedListState(
          items: [...current.items, ...fresh],
          page: result.page,
          totalPages: result.totalPages,
        );
        break;
      }
    } catch (error) {
      next = SavedListState(
        items: current.items,
        page: current.page,
        totalPages: current.totalPages,
        moreError: error,
      );
    }
    // Dropped when the list was closed or loaded again while we waited
    if (!ref.mounted || state.isLoading || !identical(state.value, loading)) {
      return;
    }
    state = AsyncData(next);
  }

  Future<ListingPage> _getPage(int page) {
    return ref
        .read(wishlistRepositoryProvider)
        .getSaved(category: query.category, page: page, size: pageSize);
  }
}
