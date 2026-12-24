import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_palette.dart';
import '../data/booking.dart';
import '../data/booking_repository.dart';

// Texts for the codes of POST /api/bookings
String bookingErrorText(BuildContext context, Object error) {
  final t = AppLocalizations.of(context);
  // Anything else than an API error comes from a bad answer, so it may be saved
  if (error is! ApiException) return t.bookingNoAnswer;

  return switch (error.code) {
    BookingRepository.noAnswer => t.bookingNoAnswer,
    'VALIDATION_FAILED' => t.bookingInvalid,
    'PAYMENT_METHOD_NOT_SUPPORTED' => t.bookingPaymentNotSupported,
    'PRICE_UNIT_NOT_SUPPORTED' => t.bookingHourNotSupported,
    'TOO_MANY_GUESTS' => t.bookingTooManyGuests,
    'FORBIDDEN' => t.bookingForbidden,
    'CANNOT_BOOK_OWN_LISTING' => t.bookingOwnListing,
    'LISTING_NOT_FOUND' => t.detailGone,
    'LISTING_NOT_AVAILABLE' => t.bookingListingNotAvailable,
    'LISTING_OCCUPIED' => t.bookingOccupied,
    'DATES_NOT_AVAILABLE' => t.bookingDatesTaken,
    'LISTING_SERVICE_UNAVAILABLE' => t.bookingServiceDown,
    _ => errorText(context, error),
  };
}

String bookingStatusText(AppLocalizations t, Booking booking, DateTime today) {
  if (booking.isPast(today)) return t.bookingPast;
  return switch (booking.status) {
    'PENDING' => t.bookingPending,
    'CONFIRMED' => t.bookingStatusConfirmed,
    'CHECKED_IN' => t.bookingCheckedIn,
    'COMPLETED' => t.bookingCompleted,
    'CANCELLED' => t.bookingCancelled,
    _ => booking.status,
  };
}

Color bookingStatusColor(
  BuildContext context,
  Booking booking,
  DateTime today,
) {
  if (booking.isPast(today)) return context.colors.textMuted;
  return switch (booking.status) {
    'PENDING' => context.colors.warning,
    'CONFIRMED' || 'CHECKED_IN' => context.colors.success,
    'CANCELLED' => context.colors.danger,
    _ => context.colors.textMuted,
  };
}

// Same as moneyText, but from cents
String centsText(int cents) {
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: cents % 100 == 0 ? 0 : 2,
  ).format(cents / 100);
}

// "3 nights", "2 days" or "1 month"
String quantityText(AppLocalizations t, String priceUnit, int quantity) {
  return switch (priceUnit) {
    'MONTH' => t.monthCount(quantity),
    'DAY' => t.dayCount(quantity),
    _ => t.nightCount(quantity),
  };
}

String guestsText(AppLocalizations t, int adults, int children) {
  return [
    t.adultCount(adults),
    if (children > 0) t.childCount(children),
  ].join(', ');
}
