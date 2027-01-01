import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme/app_palette.dart';
import 'home_icon.dart';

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
      NavTab.home => (
        const HomeIcon(),
        const HomeIcon(filled: true),
        t.navHome,
      ),
      NavTab.saved => (
        const Icon(CupertinoIcons.heart),
        const Icon(CupertinoIcons.heart_fill),
        t.navSaved,
      ),
      NavTab.chat => (
        const Icon(CupertinoIcons.chat_bubble),
        const Icon(CupertinoIcons.chat_bubble_fill),
        t.navChat,
      ),
      NavTab.bookings => (
        const Icon(CupertinoIcons.calendar),
        const Icon(CupertinoIcons.calendar),
        t.navBookings,
      ),
      NavTab.profile => (
        const Icon(CupertinoIcons.gear_alt),
        const Icon(CupertinoIcons.gear_alt_fill),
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
      OwnerTab.dashboard => (CupertinoIcons.chart_bar_square, t.ownerDashboard),
      OwnerTab.properties => (CupertinoIcons.doc_on_doc_fill, t.myProperties),
      OwnerTab.add => (CupertinoIcons.plus, t.addListing),
      OwnerTab.tenants => (CupertinoIcons.person_2, t.tenantRoster),
      OwnerTab.settings => (CupertinoIcons.gear_alt, t.settings),
    };

    return _NavItem(
      icon: Icon(icon),
      label: label,
      selected: tab == OwnerTab.properties,
      onTap: () => onTap(tab),
    );
  }
}

// Floating bar from Figma, 327 x 67. Its Scaffold needs extendBody, so the page shows behind it.
// The green is softer than in Figma, easier on the eyes
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 327),
            child: Material(
              color: context.colors.card,
              elevation: 4,
              shape: StadiumBorder(
                side: BorderSide(color: context.colors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Row(
                  children: [
                    for (final child in children) Expanded(child: child),
                  ],
                ),
              ),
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

  final Widget icon;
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
          icon: icon,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(63),
            iconSize: 24,
            foregroundColor: selected
                ? context.colors.background
                : context.colors.textPrimary,
            backgroundColor: selected ? context.colors.success : null,
          ),
        ),
      ),
    );
  }
}
