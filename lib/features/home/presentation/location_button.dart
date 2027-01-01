import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../listing/presentation/listings_provider.dart';
import 'province_provider.dart';

// "Current Location" in the Home header, opens the province list
class LocationButton extends ConsumerWidget {
  const LocationButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final colors = context.colors;
    final province = ref.watch(homeProvinceProvider);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        // Above the bottom nav of the tabs
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: colors.surface,
        builder: (context) => const _ProvinceSheet(),
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.placemark,
                  size: 14,
                  color: colors.textPrimary,
                ),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    t.currentLocation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: 12,
                  color: colors.textPrimary,
                ),
              ],
            ),
            Text(
              t.provinceCambodia(province),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProvinceSheet extends ConsumerWidget {
  const _ProvinceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final selected = ref.watch(homeProvinceProvider);
    final latest = ref.watch(homeSectionsProvider).value?.latest ?? const [];
    // Only provinces that have a listing, plus the one picked now
    final provinces = <String>[selected];
    for (final listing in latest) {
      final name = listing.province.trim();
      if (!provinces.any((p) => sameProvince(p, name))) provinces.add(name);
    }
    provinces.sort();

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                t.chooseProvince,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final province in provinces)
              ListTile(
                title: Text(province),
                selected: province == selected,
                selectedColor: context.colors.accent,
                trailing: province == selected
                    ? const Icon(CupertinoIcons.check_mark)
                    : null,
                onTap: () {
                  ref.read(homeProvinceProvider.notifier).set(province);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
