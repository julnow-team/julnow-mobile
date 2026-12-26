// Date rules of POST /api/bookings. Dates are UTC midnight, only the day counts.

const maxBookingDays = 366;
const maxBookingMonths = 12;

// Today in Phnom Penh (UTC+7), not in the phone's time zone
DateTime phnomPenhToday([DateTime? now]) {
  final local = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 7));
  return DateTime.utc(local.year, local.month, local.day);
}

DateTime addDays(DateTime date, int days) =>
    DateTime.utc(date.year, date.month, date.day + days);

// The same day n months later, or the last day of that month when it is
// shorter (31 Jan + 1 = 28 Feb). The API counts months the same way.
DateTime addMonths(DateTime date, int months) {
  final lastDay = DateTime.utc(date.year, date.month + months + 1, 0);
  return date.day >= lastDay.day
      ? lastDay
      : DateTime.utc(lastDay.year, lastDay.month, date.day);
}

DateTime lastStartDate(DateTime today) => addMonths(today, 12);

String _two(int value) => value.toString().padLeft(2, '0');

// yyyy-MM-dd for the API
String apiDate(DateTime date) =>
    '${date.year}-${_two(date.month)}-${_two(date.day)}';

// dd-mm-yyyy on screen
String showDate(DateTime date) =>
    '${_two(date.day)}-${_two(date.month)}-${date.year}';

// The same with the time in Phnom Penh
String showDateTime(DateTime time) {
  final local = time.toUtc().add(const Duration(hours: 7));
  return '${showDate(local)} ${_two(local.hour)}:${_two(local.minute)}';
}
