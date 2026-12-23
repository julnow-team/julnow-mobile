// Response of GET /api/listings/{id} (see api-contract.md, Public listings).
class ListingDetail {
  const ListingDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.subcategory,
    required this.price,
    required this.priceUnit,
    required this.discountType,
    required this.discountValue,
    required this.feeType,
    required this.feeValue,
    required this.maxGuests,
    required this.province,
    required this.area,
    required this.address,
    required this.availability,
    required this.ratingAvg,
    required this.ratingCount,
    required this.photos,
    required this.property,
    required this.vehicle,
  });

  final int id;
  final String title;
  final String? description;
  final String category; // code
  final String subcategory; // code
  final double price; // USD, before the discount
  final String priceUnit; // HOUR, DAY, NIGHT or MONTH
  final String discountType; // NONE, PERCENT or AMOUNT
  final double discountValue;
  final String feeType; // NONE, PERCENT or AMOUNT, for the booking screens
  final double feeValue;
  final int? maxGuests;
  final String province;
  final String? area;
  final String? address;
  final String availability; // AVAILABLE or OCCUPIED
  final double? ratingAvg;
  final int ratingCount;
  final List<String> photos; // urls, the cover first
  final PropertyDetails? property; // RENTAL and STAY
  final VehicleDetails? vehicle; // TRAVEL

  factory ListingDetail.fromJson(Map<String, dynamic> json) {
    final photos =
        (json['photos'] as List).cast<Map<String, dynamic>>().toList()..sort(
          (a, b) => (a['sortOrder'] as int).compareTo(b['sortOrder'] as int),
        );
    final property = json['property'] as Map<String, dynamic>?;
    final vehicle = json['vehicle'] as Map<String, dynamic>?;

    return ListingDetail(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String,
      subcategory: json['subcategory'] as String,
      price: (json['price'] as num).toDouble(),
      priceUnit: json['priceUnit'] as String,
      discountType: json['discountType'] as String,
      discountValue: (json['discountValue'] as num).toDouble(),
      feeType: json['feeType'] as String,
      feeValue: (json['feeValue'] as num).toDouble(),
      maxGuests: json['maxGuests'] as int?,
      province: json['province'] as String,
      area: json['area'] as String?,
      address: json['address'] as String?,
      availability: json['availability'] as String,
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble(),
      ratingCount: json['ratingCount'] as int,
      photos: [for (final photo in photos) photo['url'] as String],
      property: property == null ? null : PropertyDetails.fromJson(property),
      vehicle: vehicle == null ? null : VehicleDetails.fromJson(vehicle),
    );
  }
}

// Every field can be empty, the owner may leave it out
class PropertyDetails {
  const PropertyDetails({
    required this.bedrooms,
    required this.bathrooms,
    required this.sizeM2,
    required this.floor,
    required this.facing,
    required this.furnished,
    required this.buildingAgeYears,
    required this.petFriendly,
    required this.bedType,
  });

  final int? bedrooms;
  final int? bathrooms;
  final double? sizeM2;
  final String? floor;
  final String? facing;
  final String? furnished; // FULL, PARTLY or NONE
  final int? buildingAgeYears;
  final bool? petFriendly;
  final String? bedType;

  factory PropertyDetails.fromJson(Map<String, dynamic> json) {
    return PropertyDetails(
      bedrooms: json['bedrooms'] as int?,
      bathrooms: json['bathrooms'] as int?,
      sizeM2: (json['sizeM2'] as num?)?.toDouble(),
      floor: json['floor'] as String?,
      facing: json['facing'] as String?,
      furnished: json['furnished'] as String?,
      buildingAgeYears: json['buildingAgeYears'] as int?,
      petFriendly: json['petFriendly'] as bool?,
      bedType: json['bedType'] as String?,
    );
  }
}

class VehicleDetails {
  const VehicleDetails({
    required this.make,
    required this.model,
    required this.year,
    required this.spec,
  });

  final String? make;
  final String? model;
  final int? year;
  final String? spec;

  factory VehicleDetails.fromJson(Map<String, dynamic> json) {
    return VehicleDetails(
      make: json['make'] as String?,
      model: json['model'] as String?,
      year: json['year'] as int?,
      spec: json['spec'] as String?,
    );
  }
}
