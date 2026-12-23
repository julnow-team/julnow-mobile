import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';

// Price texts used by the card and the detail screen.
// "$250", or "$12.50" when there are cents. Same in both languages.
String moneyText(double value) {
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: value == value.roundToDouble() ? 0 : 2,
  ).format(value);
}

String? priceUnitText(AppLocalizations t, String unit) {
  return switch (unit) {
    'MONTH' => t.priceMonth,
    'NIGHT' => t.priceNight,
    'DAY' => t.priceDay,
    'HOUR' => t.priceHour,
    _ => null,
  };
}

// Only a label: the price is shown as sent, the app calculates no money
String? discountText(AppLocalizations t, String type, double value) {
  if (value <= 0) return null;
  return switch (type) {
    'PERCENT' => '-${NumberFormat('0.##', 'en_US').format(value)}%',
    'AMOUNT' => t.discountAmount(moneyText(value)),
    _ => null,
  };
}

class DiscountLabel extends StatelessWidget {
  const DiscountLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
