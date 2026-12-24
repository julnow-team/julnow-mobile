import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../category/data/category.dart';
import 'listings_provider.dart';

// "All" and the subcategories of the selected category
class SubcategoryChips extends ConsumerWidget {
  const SubcategoryChips({super.key, required this.category});

  final ListingCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedSubcategoryProvider);
    final select = ref.read(selectedSubcategoryProvider.notifier).select;
    final chips = [
      (code: null, name: AppLocalizations.of(context).categoryAll),
      for (final s in category.subcategories) (code: s.code, name: s.name),
    ];

    return SingleChildScrollView(
      // A new category starts at the first chip
      key: ValueKey(category.code),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          for (final chip in chips)
            Padding(
              padding: const EdgeInsets.only(right: 11),
              child: SubcategoryChip(
                label: chip.name,
                selected: selected == chip.code,
                onTap: () => select(chip.code),
              ),
            ),
        ],
      ),
    );
  }
}

class SubcategoryChip extends StatelessWidget {
  const SubcategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(20));

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? context.colors.fill : context.colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: context.colors.border, width: 0.5),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          // Min size from Figma, grows with large text
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 135, minHeight: 30),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
