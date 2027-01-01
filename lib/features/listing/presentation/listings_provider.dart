import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../category/data/category.dart';
import '../../category/presentation/categories_provider.dart';
import '../data/listing.dart';
import '../data/listing_detail.dart';
import '../data/listing_repository.dart';

// Code of the selected subcategory, null = All
final selectedSubcategoryProvider =
    NotifierProvider<SelectedSubcategory, String?>(SelectedSubcategory.new);

class SelectedSubcategory extends Notifier<String?> {
  @override
  String? build() {
    // Back to All when the category changes
    ref.watch(selectedCategoryProvider);
    return null;
  }

  void select(String? code) => state = code;
}

// Text of the search box, null = no search
final searchTextProvider = NotifierProvider<SearchText, String?>(
  SearchText.new,
);

class SearchText extends Notifier<String?> {
  // The API takes at most 100 characters
  static const maxLength = 100;

  @override
  String? build() => null;

  void search(String text) {
    var value = text.trim();
    if (value.length > maxLength) value = value.substring(0, maxLength);
    state = value.isEmpty ? null : value;
  }
}

typedef HomeSection = ({ListingCategory category, List<Listing> items});

typedef HomeData = ({List<Listing> latest, List<HomeSection> sections});

// Home with All: the newest listings for the top of the page, then the newest
// 3 of each category, empty categories left out
final homeSectionsProvider = FutureProvider.autoDispose<HomeData>((ref) async {
  final repository = ref.watch(listingRepositoryProvider);
  final categories = await ref.watch(categoriesProvider.future);
  final [latest, ...pages] = await Future.wait([
    // 50 is the most the API gives in one page
    repository.getListings(size: 50),
    for (final category in categories)
      repository.getListings(category: category.code, size: 3),
  ]);
  return (
    latest: latest.items,
    sections: [
      for (final (index, category) in categories.indexed)
        if (pages[index].items.isNotEmpty)
          (category: category, items: pages[index].items),
    ],
  );
});

typedef ListingQuery = ({String? category, String? subcategory, String? q});

class ListingFeedState {
  const ListingFeedState({
    required this.items,
    required this.page,
    required this.totalPages,
    this.loadingMore = false,
    this.moreError,
  });

  final List<Listing> items;
  final int page; // last page loaded
  final int totalPages;
  final bool loadingMore;
  final Object? moreError; // the next page failed, the cards stay

  bool get hasMore => page + 1 < totalPages;
}

// The filtered or searched list, loaded page by page
final listingFeedProvider = AsyncNotifierProvider.autoDispose
    .family<ListingFeed, ListingFeedState, ListingQuery>(ListingFeed.new);

class ListingFeed extends AsyncNotifier<ListingFeedState> {
  ListingFeed(this.query);

  final ListingQuery query;

  @override
  Future<ListingFeedState> build() async {
    final result = await _getPage(0);
    return ListingFeedState(
      items: result.items,
      page: result.page,
      totalPages: result.totalPages,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (state.isLoading || current == null) return;
    if (current.loadingMore || !current.hasMore) return;

    final loading = ListingFeedState(
      items: current.items,
      page: current.page,
      totalPages: current.totalPages,
      loadingMore: true,
    );
    state = AsyncData(loading);

    ListingFeedState next;
    try {
      final result = await _getPage(current.page + 1);
      // A new listing pushes the old ones down, so skip ids we already have
      final ids = {for (final item in current.items) item.id};
      next = ListingFeedState(
        items: [
          ...current.items,
          ...result.items.where((item) => !ids.contains(item.id)),
        ],
        page: result.page,
        totalPages: result.totalPages,
      );
    } catch (error) {
      next = ListingFeedState(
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

  Future<ListingPage> _getPage(int page) {
    return ref
        .read(listingRepositoryProvider)
        .getListings(
          category: query.category,
          subcategory: query.subcategory,
          q: query.q,
          page: page,
        );
  }
}

final listingDetailProvider = FutureProvider.autoDispose
    .family<ListingDetail, int>(
      (ref, id) => ref.watch(listingRepositoryProvider).getListing(id),
    );
