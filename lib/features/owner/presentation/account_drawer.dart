import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/language_button.dart';
import '../../auth/presentation/session_provider.dart';
import 'become_owner_dialog.dart';
import 'owner_mode_provider.dart';

// Side menu from Figma, only the rows that work today
class AccountDrawer extends ConsumerWidget {
  const AccountDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final loggedIn = ref.watch(loggedInProvider);
    final isOwner = ref.watch(isOwnerProvider);
    final ownerMode = isOwner && ref.watch(ownerModeProvider);

    Future<void> switchMode(bool toOwner) async {
      final router = GoRouter.of(context);
      final mode = ref.read(ownerModeProvider.notifier);
      if (toOwner && !isOwner) {
        final upgraded = await showDialog<bool>(
          context: context,
          builder: (context) => const BecomeOwnerDialog(),
        );
        if (upgraded != true) return;
      }
      await mode.set(toOwner);
      router.go(toOwner ? '/my-properties' : '/');
    }

    return Drawer(
      backgroundColor: context.colors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(8),
          children: [
            if (loggedIn)
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: context.colors.fill,
                  selectedForegroundColor: context.colors.textPrimary,
                  foregroundColor: context.colors.textPrimary,
                ),
                segments: [
                  ButtonSegment(value: false, label: Text(t.modeTenant)),
                  ButtonSegment(value: true, label: Text(t.modeOwner)),
                ],
                selected: {ownerMode},
                onSelectionChanged: (value) => switchMode(value.first),
              ),
            Divider(color: context.colors.border),
            ListTile(
              leading: const Icon(CupertinoIcons.globe),
              title: Text(t.language),
              trailing: const LanguageButton(),
            ),
            if (loggedIn && !ownerMode)
              ListTile(
                leading: const Icon(CupertinoIcons.calendar),
                title: Text(t.myBookings),
                onTap: () {
                  final router = GoRouter.of(context);
                  Scaffold.of(context).closeDrawer();
                  router.go('/bookings');
                },
              ),
            if (loggedIn) ...[
              ListTile(
                leading: const Icon(CupertinoIcons.gear_alt),
                title: Text(t.settings),
                onTap: () {
                  final router = GoRouter.of(context);
                  Scaffold.of(context).closeDrawer();
                  // Owner mode is outside the tabs, so Settings opens on top
                  if (ownerMode) {
                    router.push('/owner-settings');
                  } else {
                    router.go('/settings');
                  }
                },
              ),
              Divider(color: context.colors.border),
              ListTile(
                leading: Icon(
                  CupertinoIcons.square_arrow_right,
                  color: context.colors.danger,
                ),
                title: Text(
                  t.logOut,
                  style: TextStyle(color: context.colors.danger),
                ),
                onTap: () async {
                  final router = GoRouter.of(context);
                  final session = ref.read(sessionProvider.notifier);
                  final mode = ref.read(ownerModeProvider.notifier);
                  Scaffold.of(context).closeDrawer();
                  await mode.set(false);
                  await session.signOut();
                  router.go('/');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
