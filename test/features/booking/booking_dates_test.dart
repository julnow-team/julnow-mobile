import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/features/booking/data/booking_dates.dart';

DateTime day(int year, int month, int day) => DateTime.utc(year, month, day);

void main() {
  test('today is the date in Phnom Penh', () {
    expect(phnomPenhToday(DateTime.utc(2027, 1, 10, 16, 59)), day(2027, 1, 10));
    expect(phnomPenhToday(DateTime.utc(2027, 1, 10, 17)), day(2027, 1, 11));
  });

  test('a month later is the same day', () {
    expect(addMonths(day(2027, 1, 10), 1), day(2027, 2, 10));
    expect(addMonths(day(2027, 11, 30), 2), day(2028, 1, 30));
  });

  test('a shorter month ends on its last day', () {
    expect(addMonths(day(2027, 1, 29), 1), day(2027, 2, 28));
    expect(addMonths(day(2027, 1, 31), 1), day(2027, 2, 28));
    expect(addMonths(day(2028, 1, 31), 1), day(2028, 2, 29));
    expect(addMonths(day(2027, 1, 31), 2), day(2027, 3, 31));
    expect(addMonths(day(2027, 1, 31), 3), day(2027, 4, 30));
    expect(addMonths(day(2028, 2, 29), 12), day(2029, 2, 28));
  });

  // The rule of booking-service: plusMonths(n) from the start gives the end
  test('every offered month end is whole months for the API', () {
    for (var i = 0; i < 800; i++) {
      final start = addDays(day(2027, 1, 1), i);
      for (var n = 1; n <= maxBookingMonths; n++) {
        final end = addMonths(start, n);
        var months = (end.year - start.year) * 12 + end.month - start.month;
        if (end.day < start.day) months--;
        if (addMonths(start, months) != end) months++;

        expect(addMonths(start, months), end, reason: '$start + $n');
        expect(months, n, reason: '$start + $n');
        expect(end.difference(start).inDays, lessThanOrEqualTo(366));
      }
    }
  });

  test('formats', () {
    expect(apiDate(day(2027, 3, 5)), '2027-03-05');
    expect(showDate(day(2027, 3, 5)), '05-03-2027');
  });
}
