import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';

// Floating bar from Figma: Home, Saved, Chat, Bookings, Profile.
// The screen decides what each index opens.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final items = [
      (Icons.home_outlined, Icons.home_rounded, t.navHome),
      (Icons.favorite_border, Icons.favorite, t.navSaved),
      (Icons.chat_bubble_outline, Icons.chat_bubble, t.navChat),
      (Icons.calendar_month_outlined, Icons.calendar_month, t.navBookings),
      (Icons.manage_accounts_outlined, Icons.manage_accounts, t.navProfile),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Material(
          color: AppColors.listingCard,
          shape: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Row(
              children: [
                for (final (index, (icon, activeIcon, label)) in items.indexed)
                  Expanded(
                    child: _NavItem(
                      icon: index == selectedIndex ? activeIcon : icon,
                      label: label,
                      selected: index == selectedIndex,
                      onTap: () => onTap(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Icon only, the label is for the tooltip and screen readers
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Center(
        heightFactor: 1,
        child: IconButton(
          onPressed: onTap,
          tooltip: label,
          icon: Icon(icon, size: 28),
          style: IconButton.styleFrom(
            fixedSize: const Size.square(60),
            foregroundColor: AppColors.textPrimary,
            backgroundColor: selected ? AppColors.price : null,
          ),
        ),
      ),
    );
  }
}
