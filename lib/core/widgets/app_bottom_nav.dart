import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_palette.dart';

// Figma order, the same as the route branches
enum NavTab { home, saved, chat, bookings, profile }

// Owner mode, Figma order
enum OwnerTab { dashboard, properties, add, tenants, settings }

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.selected, required this.onTap});

  final NavTab selected;
  final ValueChanged<NavTab> onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return _FloatingBar(
      children: [for (final tab in NavTab.values) _item(t, tab)],
    );
  }

  Widget _item(AppLocalizations t, NavTab tab) {
    final (icon, activeIcon, label) = switch (tab) {
      NavTab.home => (Icons.home_outlined, Icons.home_rounded, t.navHome),
      NavTab.saved => (Icons.favorite_border, Icons.favorite, t.navSaved),
      NavTab.chat => (Icons.chat_bubble_outline, Icons.chat_bubble, t.navChat),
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

// The same bar for owner mode. My Properties is the only screen with it.
class OwnerBottomNav extends StatelessWidget {
  const OwnerBottomNav({super.key, required this.onTap});

  final ValueChanged<OwnerTab> onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return _FloatingBar(
      children: [for (final tab in OwnerTab.values) _item(t, tab)],
    );
  }

  Widget _item(AppLocalizations t, OwnerTab tab) {
    final (icon, label) = switch (tab) {
      OwnerTab.dashboard => (Icons.insert_chart_outlined, t.ownerDashboard),
      OwnerTab.properties => (Icons.description, t.myProperties),
      OwnerTab.add => (Icons.add, t.addListing),
      OwnerTab.tenants => (Icons.group_outlined, t.tenantRoster),
      OwnerTab.settings => (Icons.manage_accounts_outlined, t.settings),
    };

    return _NavItem(
      icon: icon,
      label: label,
      selected: tab == OwnerTab.properties,
      onTap: () => onTap(tab),
    );
  }
}

// Floating bar from Figma
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Material(
          color: context.colors.card,
          shape: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Row(
              children: [for (final child in children) Expanded(child: child)],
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
