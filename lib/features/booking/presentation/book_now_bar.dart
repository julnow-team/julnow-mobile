import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../../auth/presentation/session_provider.dart';
import '../../listing/data/listing_detail.dart';
import 'booking_widgets.dart';

// Why the API would refuse a booking, null = can be booked
String? cannotBookReason(AppLocalizations t, ListingDetail listing) {
  if (listing.availability == 'OCCUPIED') return t.bookingOccupied;
  if (listing.priceUnit == 'HOUR') return t.bookingHourNotSupported;
  return null;
}

// Opens Login, true when the user came back logged in
Future<bool> askLogin(BuildContext context) async {
  final result = await context.push<AuthResult>('/login');
  return result == AuthResult.loggedIn;
}

// "Book now" at the bottom of the listing detail
class BookNowBar extends ConsumerWidget {
  const BookNowBar({super.key, required this.listing});

  final ListingDetail listing;

  // A guest logs in first, then goes on to the booking
  Future<void> _book(BuildContext context, bool loggedIn) async {
    if (!loggedIn && !await askLogin(context)) return;
    if (context.mounted) context.push('/listings/${listing.id}/book');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final reason = cannotBookReason(t, listing);
    final loggedIn = ref.watch(loggedInProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reason != null) ...[
              Text(
                reason,
                textAlign: TextAlign.center,
                style: mutedStyle(context),
              ),
              const SizedBox(height: 6),
            ],
            AppButton(
              label: t.bookNow,
              onPressed: reason != null ? null : () => _book(context, loggedIn),
            ),
          ],
        ),
      ),
    );
  }
}
