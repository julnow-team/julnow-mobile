import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_palette.dart';

// Tabs that work, in Figma order. Figma also has Chat:
// add it here (with a route branch) when its screen is built.
enum NavTab { home, saved, bookings, profile }

// Floating bar from Figma
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.selected, required this.onTap});

  final NavTab selected;
  final ValueChanged<NavTab> onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Material(
          color: context.colors.card,
          shape: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Row(
              children: [
                for (final tab in NavTab.values) Expanded(child: _item(t, tab)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(AppLocalizations t, NavTab tab) {
    final (icon, activeIcon, label) = switch (tab) {
      NavTab.home => (Icons.home_outlined, Icons.home_rounded, t.navHome),
      NavTab.saved => (Icons.favorite_border, Icons.favorite, t.navSaved),
      NavTab.bookings => (
        Icons.calendar_month_outlined,
        Icons.calendar_month,
        t.navBookings,
      ),
      NavTab.profile => (
        Icons.manage_accounts_outlined,
        Icons.manage_accounts,
        t.settings,
      ),
    };
    final active = tab == selected;

    return _NavItem(
      icon: active ? activeIcon : icon,
      label: label,
      selected: active,
      onTap: () => onTap(tab),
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
            foregroundColor: selected
                ? Colors.white
                : context.colors.textPrimary,
            backgroundColor: selected ? context.colors.price : null,
          ),
        ),
      ),
    );
  }
}
