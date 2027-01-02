import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/coming_soon.dart';
import '../../wishlist/presentation/heart_button.dart';

// Parts of the Figma detail screen that have no API yet

// Three dots next to the heart
class ListingMenuButton extends StatelessWidget {
  const ListingMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    // The value of an item is the icon of its sheet. CupertinoIcons.share looks like export
    return PopupMenuButton<IconData>(
      tooltip: t.moreOptions,
      padding: EdgeInsets.zero,
      iconSize: 24,
      style: photoButtonStyle(context, 40),
      icon: const Icon(CupertinoIcons.ellipsis_vertical),
      onSelected: (icon) => showComingSoon(context, icon: icon),
      itemBuilder: (context) => [
        for (final (icon, label) in [
          (Icons.share_outlined, t.share),
          (CupertinoIcons.flag, t.report),
          (CupertinoIcons.nosign, t.block),
        ])
          PopupMenuItem(
            value: icon,
            child: Row(
              children: [Icon(icon), const SizedBox(width: 12), Text(label)],
            ),
          ),
      ],
    );
  }
}

// Overview is the page itself, the other tabs are not built
class ListingTabs extends StatelessWidget {
  const ListingTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tabs = [
      (t.tabOverview, null),
      (t.tabAmenities, CupertinoIcons.list_bullet),
      (t.location, CupertinoIcons.map),
      (t.tabReviews, CupertinoIcons.star),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          for (final (index, (label, icon)) in tabs.indexed) ...[
            if (index > 0) const SizedBox(width: 5),
            Expanded(
              child: _Tab(
                label: label,
                selected: icon == null,
                onTap: icon == null
                    ? null
                    : () => showComingSoon(context, icon: icon),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : context.colors.card,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 44,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            // Long words get smaller on narrow screens
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The API sends no owner name or photo, so only "Owner"
class ListingOwnerRow extends StatelessWidget {
  const ListingOwnerRow({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: context.colors.card,
            child: Icon(
              CupertinoIcons.person,
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              t.modeOwner,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton(
            onPressed: () =>
                showComingSoon(context, icon: CupertinoIcons.chat_bubble),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            child: Text(t.message),
          ),
        ],
      ),
    );
  }
}
