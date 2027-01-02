import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/line_icon.dart';
import '../data/listing_detail.dart';

String _sizeText(double sizeM2) =>
    '${NumberFormat('0.##', 'en_US').format(sizeM2)} m²';

Widget _typeIcon(String subcategory) => switch (subcategory) {
  'MOTO' => const LineIcon(LineIconShape.moto),
  'CAR' => const LineIcon(LineIconShape.car),
  'BIKE' => const LineIcon(LineIconShape.bike),
  'CONDO' || 'APARTMENT' || 'HOTEL' => const LineIcon(LineIconShape.building),
  _ => const Icon(CupertinoIcons.house_alt),
};

// Bed, bath and size boxes of a property. Empty values are left out.
class ListingStats extends StatelessWidget {
  const ListingStats({super.key, required this.property});

  final PropertyDetails property;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final stats = [
      if (property.bedrooms case final count?)
        (const LineIcon(LineIconShape.bed), t.bedCount(count)),
      if (property.bathrooms case final count?)
        (const LineIcon(LineIconShape.bath), t.bathCount(count)),
      if (property.sizeM2 case final size?)
        (
          const Icon(CupertinoIcons.arrow_up_left_arrow_down_right),
          _sizeText(size),
        ),
    ];
    if (stats.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          for (final (index, (icon, text)) in stats.indexed) ...[
            if (index > 0) const SizedBox(width: 5),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 54),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.colors.card,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(width: 8),
                    Flexible(child: Text(text)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// The "Key information" box. The rows depend on what the listing has.
class ListingKeyInfo extends StatelessWidget {
  const ListingKeyInfo({
    super.key,
    required this.listing,
    required this.typeName,
  });

  final ListingDetail listing;
  final String? typeName; // subcategory name, null until categories load

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final property = listing.property;
    final furnished = switch (property?.furnished) {
      'FULL' => t.furnishedFull,
      'PARTLY' => t.furnishedPartly,
      'NONE' => t.furnishedNone,
      _ => null,
    };
    final age = property?.buildingAgeYears;
    final pets = property?.petFriendly;

    final rows = [
      (_typeIcon(listing.subcategory), t.infoType, typeName),
      (
        const LineIcon(LineIconShape.bed),
        t.infoBedrooms,
        property?.bedrooms?.toString(),
      ),
      (
        const LineIcon(LineIconShape.bath),
        t.infoBathrooms,
        property?.bathrooms?.toString(),
      ),
      (
        const Icon(CupertinoIcons.arrow_up_left_arrow_down_right),
        t.infoSize,
        property?.sizeM2 == null ? null : _sizeText(property!.sizeM2!),
      ),
      (const LineIcon(LineIconShape.stairs), t.infoFloor, property?.floor),
      (const Icon(CupertinoIcons.compass), t.infoFacing, property?.facing),
      (const LineIcon(LineIconShape.bed), t.infoBedType, property?.bedType),
      (const LineIcon(LineIconShape.sofa), t.infoFurnished, furnished),
      (
        const Icon(CupertinoIcons.clock),
        t.infoBuildingAge,
        age == null ? null : t.yearCount(age),
      ),
      (
        const LineIcon(LineIconShape.paw),
        t.infoPets,
        pets == null ? null : (pets ? t.answerYes : t.answerNo),
      ),
      (
        const Icon(CupertinoIcons.person_2),
        t.infoGuests,
        listing.maxGuests?.toString(),
      ),
      (const Icon(CupertinoIcons.wrench), t.infoSpec, listing.vehicle?.spec),
    ].where((row) => row.$3 != null && row.$3!.isNotEmpty).toList();
    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.detailInfo,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          for (final (index, (icon, label, value)) in rows.indexed) ...[
            if (index > 0) Divider(height: 1, color: context.colors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  IconTheme.merge(
                    data: const IconThemeData(size: 18),
                    child: icon,
                  ),
                  const SizedBox(width: 8),
                  Text(label, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value!,
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
