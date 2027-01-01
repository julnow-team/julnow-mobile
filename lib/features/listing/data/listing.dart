// One item of GET /api/listings (see api-contract.md, Public listings).
class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.category,
    required this.subcategory,
    required this.price,
    required this.priceUnit,
    required this.discountType,
    required this.discountValue,
    required this.province,
    required this.area,
    required this.availability,
    required this.coverUrl,
    required this.ratingAvg,
    required this.ratingCount,
    required this.createdAt,
    this.isFeatured = false,
  });

  final int id;
  final String title;
  final String category; // code
  final String subcategory; // code
  final double price; // USD, before the discount
  final String priceUnit; // HOUR, DAY, NIGHT or MONTH
  final String discountType; // NONE, PERCENT or AMOUNT
  final double discountValue;
  final String province;
  final String? area;
  final String availability; // AVAILABLE or OCCUPIED
  final String? coverUrl;
  final double? ratingAvg;
  final int ratingCount;
  final DateTime createdAt;
  final bool isFeatured;

  // "BKK1, Phnom Penh"
  String get place => area == null ? province : '$area, $province';

  factory Listing.fromJson(Map<String, dynamic> json) {
    return Listing(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      subcategory: json['subcategory'] as String,
      price: (json['price'] as num).toDouble(),
      priceUnit: json['priceUnit'] as String,
      discountType: json['discountType'] as String,
      discountValue: (json['discountValue'] as num).toDouble(),
      province: json['province'] as String,
      area: json['area'] as String?,
      availability: json['availability'] as String,
      coverUrl: json['coverUrl'] as String?,
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble(),
      ratingCount: json['ratingCount'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      // The API does not send it yet
      isFeatured: json['isFeatured'] as bool? ?? false,
    );
  }
}

// One page of GET /api/listings
class ListingPage {
  const ListingPage({
    required this.items,
    required this.page,
    required this.totalPages,
  });

  final List<Listing> items;
  final int page; // starts at 0
  final int totalPages;

  factory ListingPage.fromJson(Map<String, dynamic> json) {
    return ListingPage(
      items: (json['items'] as List)
          .map((e) => Listing.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
