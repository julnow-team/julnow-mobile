import '../../listing/data/listing_detail.dart';
import 'owner_listing.dart';

// Body of POST and PUT /api/listings. PUT replaces the whole listing,
// so fields the form does not show are sent back too.
class ListingRequest {
  const ListingRequest({
    required this.subcategory,
    required this.title,
    required this.description,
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
    required this.latitude,
    required this.longitude,
    required this.availability,
    required this.contact,
    required this.property,
    required this.vehicle,
  });

  final String subcategory;
  final String title;
  final String description;
  final double price;
  final String priceUnit;
  final String discountType;
  final double discountValue;
  final String feeType;
  final double feeValue;
  final int? maxGuests;
  final String province;
  final String? area;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? availability; // null on a new listing = AVAILABLE
  final ListingContact contact;
  final PropertyDetails? property; // RENTAL and STAY
  final VehicleDetails? vehicle; // TRAVEL

  Map<String, dynamic> toJson() {
    return {
      'subcategory': subcategory,
      'title': title,
      'description': description,
      'price': price,
      'priceUnit': priceUnit,
      'discountType': discountType,
      'discountValue': discountValue,
      'feeType': feeType,
      'feeValue': feeValue,
      'maxGuests': maxGuests,
      'province': province,
      'area': area,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'availability': availability,
      'contact': {
        'name': contact.name,
        'phone': contact.phone,
        'email': contact.email,
        'telegram': contact.telegram,
      },
      'property': _property(),
      'vehicle': _vehicle(),
    };
  }

  // No details at all is sent as null, not as an object of nulls
  Map<String, dynamic>? _property() {
    final value = property;
    if (value == null) return null;
    return _orNull({
      'bedrooms': value.bedrooms,
      'bathrooms': value.bathrooms,
      'sizeM2': value.sizeM2,
      'floor': value.floor,
      'facing': value.facing,
      'furnished': value.furnished,
      'buildingAgeYears': value.buildingAgeYears,
      'petFriendly': value.petFriendly,
      'bedType': value.bedType,
    });
  }

  Map<String, dynamic>? _vehicle() {
    final value = vehicle;
    if (value == null) return null;
    return _orNull({
      'make': value.make,
      'model': value.model,
      'year': value.year,
      'spec': value.spec,
    });
  }

  Map<String, dynamic>? _orNull(Map<String, dynamic> map) {
    return map.values.every((value) => value == null) ? null : map;
  }
}
