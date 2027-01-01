import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../data/booking_dates.dart';
import 'booking_widgets.dart';

// Step 1: dates and guests. A monthly listing picks a start and a number of months.
class DateStep extends StatefulWidget {
  const DateStep({
    super.key,
    required this.priceUnit,
    required this.today,
    required this.start,
    required this.end,
    required this.months,
    required this.adults,
    required this.children,
    required this.maxGuests,
    required this.onStart,
    required this.onEnd,
    required this.onMonths,
    required this.onGuests,
  });

  final String priceUnit;
  final DateTime today;
  final DateTime? start;
  final DateTime? end;
  final int months;
  final int adults;
  final int children;
  final int? maxGuests;
  final ValueChanged<DateTime> onStart;
  final ValueChanged<DateTime> onEnd;
  final ValueChanged<int> onMonths;
  final void Function(int adults, int children) onGuests;

  @override
  State<DateStep> createState() => _DateStepState();
}

class _DateStepState extends State<DateStep> {
  // The calendar picks the end date when true
  bool _pickingEnd = false;

  // The calendar works with local dates, the booking with UTC ones
  DateTime _local(DateTime date) => DateTime(date.year, date.month, date.day);

  // The start day can not be picked as the end, but it must not look disabled.
  // It is the calendar's current date then, so that style is filled.
  ThemeData _showStart(BuildContext context) {
    final theme = Theme.of(context);
    return theme.copyWith(
      datePickerTheme: theme.datePickerTheme.copyWith(
        todayBackgroundColor: WidgetStatePropertyAll(theme.colorScheme.primary),
        todayForegroundColor: WidgetStatePropertyAll(
          theme.colorScheme.onPrimary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final monthly = widget.priceUnit == 'MONTH';
    final nightly = widget.priceUnit == 'NIGHT';
    final start = widget.start;
    final end = widget.end;
    final pickingEnd = !monthly && _pickingEnd && start != null;
    // The API allows at most 100 of each
    final maxGuests = widget.maxGuests;
    final adultMax = maxGuests == null ? 100 : maxGuests - widget.children;
    final childMax = maxGuests == null ? 100 : maxGuests - widget.adults;

    final first = pickingEnd ? addDays(start, 1) : widget.today;
    final last = pickingEnd
        ? addDays(start, maxBookingDays)
        : lastStartDate(widget.today);
    final selected = pickingEnd ? end : start;

    return BookingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _DateBox(
                  label: nightly ? t.checkIn : t.startDate,
                  date: start,
                  selected: !pickingEnd,
                  onTap: () => setState(() => _pickingEnd = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _DateBox(
                  label: nightly ? t.checkOut : t.endDate,
                  date: end,
                  selected: pickingEnd,
                  // A monthly end date follows from the months
                  onTap: monthly || start == null
                      ? null
                      : () => setState(() => _pickingEnd = true),
                ),
              ),
            ],
          ),
          Theme(
            data: pickingEnd ? _showStart(context) : Theme.of(context),
            child: CalendarDatePicker(
              // A new calendar for each box, so it opens on the right month
              key: ValueKey((pickingEnd, pickingEnd ? start : null)),
              initialDate: selected == null ? null : _local(selected),
              currentDate: _local(pickingEnd ? start : widget.today),
              firstDate: _local(first),
              lastDate: _local(last),
              onDateChanged: (value) {
                final date = DateTime.utc(value.year, value.month, value.day);
                if (pickingEnd) {
                  widget.onEnd(date);
                } else {
                  widget.onStart(date);
                  if (!monthly) setState(() => _pickingEnd = true);
                }
              },
            ),
          ),
          if (monthly) ...[
            BookingCounter(
              label: t.months,
              value: widget.months,
              min: 1,
              max: maxBookingMonths,
              onChanged: widget.onMonths,
            ),
            const SizedBox(height: 12),
          ],
          Text(t.guests, style: boldStyle),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: BookingCounter(
                  label: t.adults,
                  value: widget.adults,
                  min: 1,
                  max: adultMax.clamp(1, 100),
                  onChanged: (value) => widget.onGuests(value, widget.children),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BookingCounter(
                  label: t.children,
                  value: widget.children,
                  min: 0,
                  max: childMax.clamp(0, 100),
                  onChanged: (value) => widget.onGuests(widget.adults, value),
                ),
              ),
            ],
          ),
          if (maxGuests != null) ...[
            const SizedBox(height: 4),
            Text(t.maxGuestsNote(maxGuests), style: mutedStyle(context)),
          ],
        ],
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox({
    required this.label,
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final DateTime? date;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final value = date;

    return Material(
      color: context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: selected
            ? BorderSide(color: context.colors.warning)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              const Icon(CupertinoIcons.calendar, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: boldStyle),
                    Text(
                      value == null ? '—' : showDate(value),
                      style: mutedStyle(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
