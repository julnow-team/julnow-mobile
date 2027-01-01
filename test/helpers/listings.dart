import 'package:julnow_mobile/features/listing/data/listing.dart';
import 'package:julnow_mobile/features/listing/data/listing_detail.dart';
import 'package:julnow_mobile/features/listing/data/listing_repository.dart';

Listing sampleListing(
  int id, {
  String? title,
  Map<String, dynamic> changes = const {},
}) {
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
    ...changes,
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
  FakeListingRepository(this.answer, {this.detail});

  Future<ListingPage> Function(ListingCall call) answer;
  final List<ListingCall> calls = [];

  Future<ListingDetail> Function(int id)? detail;
  final List<int> detailCalls = [];

  @override
  Future<ListingDetail> getListing(int id) {
    detailCalls.add(id);
    return detail!(id);
  }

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

// A RENTAL detail, change fields with [changes]
Map<String, dynamic> detailJson([Map<String, dynamic> changes = const {}]) {
  return {
    'id': 31,
    'title': 'Studio near AEON Mall',
    'description': 'Quiet room, 5 minutes to AEON Mall',
    'category': 'RENTAL',
    'subcategory': 'ROOM',
    'price': 250,
    'priceUnit': 'MONTH',
    'discountType': 'NONE',
    'discountValue': 0,
    'feeType': 'PERCENT',
    'feeValue': 5,
    'maxGuests': 2,
    'province': 'Phnom Penh',
    'area': 'BKK1',
    'address': 'Street 57',
    'latitude': 11.5499,
    'longitude': 104.9282,
    'availability': 'AVAILABLE',
    'ratingAvg': 4.5,
    'ratingCount': 12,
    'photos': <Map<String, dynamic>>[],
    'property': {
      'bedrooms': 1,
      'bathrooms': 2,
      'sizeM2': 28,
      'floor': '3rd',
      'facing': 'East',
      'furnished': 'FULL',
      'buildingAgeYears': 5,
      'petFriendly': false,
      'bedType': '1 Queen Bed',
    },
    'vehicle': null,
    'createdAt': '2026-12-01T08:30:00Z',
    ...changes,
  };
}

ListingDetail sampleDetail([Map<String, dynamic> changes = const {}]) {
  return ListingDetail.fromJson(detailJson(changes));
}
