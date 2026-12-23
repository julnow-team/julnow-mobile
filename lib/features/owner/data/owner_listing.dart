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

// A photo of an own listing, the id is for delete and order
class ListingPhoto {
  const ListingPhoto({required this.id, required this.url});

  final int id;
  final String url;

  // The one with sortOrder 0 comes first, it is the cover
  static List<ListingPhoto> listFromJson(List<dynamic> json) {
    final photos = json.cast<Map<String, dynamic>>().toList()
      ..sort(
        (a, b) => (a['sortOrder'] as int).compareTo(b['sortOrder'] as int),
      );
    return [
      for (final photo in photos)
        ListingPhoto(id: photo['id'] as int, url: photo['url'] as String),
    ];
  }
}

// Response of GET /api/listings/mine/{id}: the public detail and owner fields
class OwnerListing {
  const OwnerListing({
    required this.detail,
    required this.status,
    required this.contact,
    this.photos = const [],
    this.latitude,
    this.longitude,
    this.moderation,
  });

  final ListingDetail detail;
  final String status;
  final ListingContact contact;
  final List<ListingPhoto> photos;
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
      photos: ListingPhoto.listFromJson(json['photos'] as List),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      moderation: moderation == null ? null : Moderation.fromJson(moderation),
    );
  }
}
