import '../../listing/data/listing.dart';

// The newest admin decision on a listing
class Moderation {
  const Moderation({
    required this.action,
    this.reason,
    required this.createdAt,
  });

  final String action; // for example REQUEST_CHANGES, REJECT or PAUSE
  final String? reason; // free text of the admin
  final DateTime createdAt;

  factory Moderation.fromJson(Map<String, dynamic> json) {
    return Moderation(
      action: json['action'] as String,
      reason: json['reason'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

// PENDING_REVIEW, REJECTED and PAUSED listings can't be changed
bool canEditListing(String status) =>
    status == 'ACTIVE' || status == 'CHANGES_REQUESTED';

// One item of GET /api/listings/mine: a list item with status and moderation
class MyListing {
  const MyListing({
    required this.listing,
    required this.status,
    this.moderation,
  });

  final Listing listing;
  // PENDING_REVIEW, ACTIVE, CHANGES_REQUESTED, REJECTED or PAUSED
  final String status;
  final Moderation? moderation;

  int get id => listing.id;

  // The decision that explains the current status, null when there is none
  Moderation? get statusReason {
    final action = switch (status) {
      'CHANGES_REQUESTED' => 'REQUEST_CHANGES',
      'REJECTED' => 'REJECT',
      'PAUSED' => 'PAUSE',
      _ => null,
    };
    return action != null && moderation?.action == action ? moderation : null;
  }

  factory MyListing.fromJson(Map<String, dynamic> json) {
    final moderation = json['moderation'] as Map<String, dynamic>?;
    return MyListing(
      listing: Listing.fromJson(json),
      status: json['status'] as String,
      moderation: moderation == null ? null : Moderation.fromJson(moderation),
    );
  }
}

// One page of GET /api/listings/mine
class MyListingPage {
  const MyListingPage({
    required this.items,
    required this.page,
    required this.totalPages,
  });

  final List<MyListing> items;
  final int page;
  final int totalPages;

  factory MyListingPage.fromJson(Map<String, dynamic> json) {
    return MyListingPage(
      items: [
        for (final item in json['items'] as List)
          MyListing.fromJson(item as Map<String, dynamic>),
      ],
      page: json['page'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
