import '../../listing/data/listing_detail.dart';
import 'my_listing.dart';

class ListingContact {
  const ListingContact({this.name, this.phone, this.email, this.telegram});

  final String? name;
  final String? phone;
  final String? email;
  final String? telegram;

  factory ListingContact.fromJson(Map<String, dynamic> json) {
    return ListingContact(
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      telegram: json['telegram'] as String?,
    );
  }
}

// Response of GET /api/listings/mine/{id}: the public detail and owner fields
class OwnerListing {
  const OwnerListing({
    required this.detail,
    required this.status,
    required this.contact,
    this.latitude,
    this.longitude,
    this.moderation,
  });

  final ListingDetail detail;
  final String status;
  final ListingContact contact;
  final double? latitude;
  final double? longitude;
  final Moderation? moderation;

  // The API takes PUT for these only
  bool get canEdit => canEditListing(status);

  factory OwnerListing.fromJson(Map<String, dynamic> json) {
    final contact = json['contact'] as Map<String, dynamic>?;
    final moderation = json['moderation'] as Map<String, dynamic>?;
    return OwnerListing(
      detail: ListingDetail.fromJson(json),
      status: json['status'] as String,
      contact: contact == null
          ? const ListingContact()
          : ListingContact.fromJson(contact),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      moderation: moderation == null ? null : Moderation.fromJson(moderation),
    );
  }
}
