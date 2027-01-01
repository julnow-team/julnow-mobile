import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../data/category.dart';

// Card size from Figma (Home, categories row)
const categoryCardWidth = 90.0;
const categoryCardHeight = 87.0;
const _radius = BorderRadius.all(Radius.circular(18));

// Background when the category has no image
const _noImageGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.surface, AppColors.background],
);

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ListingCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      selected: selected,
      onTap: onTap,
      background: category.imageUrl == null
          ? const DecoratedBox(
              decoration: BoxDecoration(gradient: _noImageGradient),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(gradient: _noImageGradient),
                ),
                // Dim the photo so the white text stays readable
                Image.network(
                  category.imageUrl!,
                  fit: BoxFit.cover,
                  opacity: const AlwaysStoppedAnimation(0.4),
                  errorBuilder: (context, error, stack) =>
                      const SizedBox.shrink(),
                ),
              ],
            ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 6, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Flexible: with large system text it cuts instead of overflowing
            Flexible(
              child: Text(
                category.subcategories.map((s) => s.name).join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// First card in the row: no filter
class AllCategoriesCard extends StatelessWidget {
  const AllCategoriesCard({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      selected: selected,
      onTap: onTap,
      background: const ColoredBox(color: AppColors.deepPurple),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            CupertinoIcons.square_grid_2x2,
            size: 34,
            color: Colors.white,
          ),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              AppLocalizations.of(context).categoryAll,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Rounded card with the thin border. Selected = thicker light purple border.
class _CardFrame extends StatelessWidget {
  const _CardFrame({
    required this.selected,
    required this.onTap,
    required this.background,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: SizedBox(
        width: categoryCardWidth,
        height: categoryCardHeight,
        child: ClipRRect(
          borderRadius: _radius,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  background,
                  child,
                  // Border on top so the image never covers it
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: _radius,
                        border: Border.all(
                          color: selected
                              ? context.colors.accent
                              : context.colors.cardBorder,
                          width: selected ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
