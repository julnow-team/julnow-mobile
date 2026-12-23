import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/booking.dart';
import '../data/booking_repository.dart';

class BookingListState {
  const BookingListState({
    required this.items,
    required this.page,
    required this.totalPages,
    this.loadingMore = false,
    this.moreError,
  });

  final List<Booking> items;
  final int page; // last page loaded
  final int totalPages;
  final bool loadingMore;
  final Object? moreError; // the next page failed, the cards stay

  bool get hasMore => page + 1 < totalPages;
}

// Keyed by the access token, so another login never sees these bookings
final myBookingsProvider = AsyncNotifierProvider.autoDispose
    .family<MyBookings, BookingListState, String>(MyBookings.new);

class MyBookings extends AsyncNotifier<BookingListState> {
  MyBookings(this.session);

  final String session;

  @override
  Future<BookingListState> build() async {
    final result = await ref.watch(bookingRepositoryProvider).getMine();
    return BookingListState(
      items: result.items,
      page: result.page,
      totalPages: result.totalPages,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (state.isLoading || current == null) return;
    if (current.loadingMore || !current.hasMore) return;

    final loading = BookingListState(
      items: current.items,
      page: current.page,
      totalPages: current.totalPages,
      loadingMore: true,
    );
    state = AsyncData(loading);

    BookingListState next;
    try {
      final result = await ref
          .read(bookingRepositoryProvider)
          .getMine(page: current.page + 1);
      // A new booking pushes the old ones down, so skip ids we already have
      final ids = {for (final item in current.items) item.id};
      next = BookingListState(
        items: [
          ...current.items,
          ...result.items.where((item) => !ids.contains(item.id)),
        ],
        page: result.page,
        totalPages: result.totalPages,
      );
    } catch (error) {
      next = BookingListState(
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

final bookingDetailProvider = FutureProvider.autoDispose
    .family<Booking, ({String session, int id})>(
      (ref, key) => ref.watch(bookingRepositoryProvider).getById(key.id),
    );
