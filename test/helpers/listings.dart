import 'package:julnow_mobile/features/listing/data/listing.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';

Listing sampleListing(int id, {String? title}) {
  return Listing.fromJson({
    'id': id,
    'title': title ?? 'Listing $id',
    'category': 'RENTAL',
    'subcategory': 'ROOM',
    'price': 250,
    'priceUnit': 'MONTH',
    'discountType': 'NONE',
    'discountValue': 0,
    'province': 'Phnom Penh',
    'area': 'BKK1',
    'availability': 'AVAILABLE',
    'coverUrl': null,
    'ratingAvg': null,
    'ratingCount': 0,
    'createdAt': '2026-12-01T08:30:00Z',
  });
}

ListingPage pageOf(List<int> ids, {int page = 0, int totalPages = 1}) {
  return ListingPage(
    items: [for (final id in ids) sampleListing(id)],
    page: page,
    totalPages: totalPages,
  );
}

typedef ListingCall = ({
  String? category,
  String? subcategory,
  String? q,
  int page,
  int size,
});

// Answers from a function and remembers every call
class FakeListingRepository implements ListingRepository {
  FakeListingRepository(this.answer);

  Future<ListingPage> Function(ListingCall call) answer;
  final List<ListingCall> calls = [];

  @override
  Future<ListingPage> getListings({
    String? category,
    String? subcategory,
    String? q,
    int page = 0,
    int size = 10,
  }) {
    final call = (
      category: category,
      subcategory: subcategory,
      q: q,
      page: page,
      size: size,
    );
    calls.add(call);
    return answer(call);
  }
}
