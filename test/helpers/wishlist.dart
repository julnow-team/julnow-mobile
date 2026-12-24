import 'dart:async';

import 'package:julnow_mobile/features/listing/data/listing.dart';
import 'package:julnow_mobile/features/wishlist/data/wishlist_repository.dart';

import 'listings.dart';

// Every save and remove waits until the test answers it
class FakeWishlistRepository implements WishlistRepository {
  final List<String> calls = [];
  final List<Completer<void>> waiting = [];
  Future<Set<int>> Function() ids = () async => {};

  @override
  Future<void> save(int listingId) => _send('PUT $listingId');

  @override
  Future<void> remove(int listingId) => _send('DELETE $listingId');

  Future<void> _send(String call) {
    calls.add(call);
    final answer = Completer<void>();
    waiting.add(answer);
    return answer.future;
  }

  @override
  Future<Set<int>> getIds() {
    calls.add('ids');
    return ids();
  }

  @override
  Future<ListingPage> getSaved({
    String? category,
    int page = 0,
    int size = 10,
  }) async => pageOf([]);
}
