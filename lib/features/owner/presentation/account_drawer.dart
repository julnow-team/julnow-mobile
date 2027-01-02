import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/line_icon.dart';
import '../../auth/presentation/session_provider.dart';
import '../../profile/presentation/profile_avatar.dart';
import '../../profile/presentation/profile_provider.dart';
import 'become_owner_dialog.dart';
import 'owner_mode_provider.dart';

// Side menu from Figma
class AccountDrawer extends ConsumerWidget {
  const AccountDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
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
            if (session != null) ...[
              _ProfileRow(session: session),
              Divider(color: context.colors.border),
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
            ],
            Divider(color: context.colors.border),
            ListTile(
              leading: const Icon(CupertinoIcons.globe),
              title: Text(t.language),
              trailing: const LanguageButton(),
            ),
            Divider(color: context.colors.border),
            if (session != null)
              ListTile(
                leading: const Icon(CupertinoIcons.person),
                title: Text(t.myProfile),
                onTap: () {
                  final router = GoRouter.of(context);
                  Scaffold.of(context).closeDrawer();
                  router.push('/profile/edit');
                },
              ),
            if (session != null && !ownerMode)
              ListTile(
                leading: const Icon(CupertinoIcons.calendar),
                title: Text(t.myBookings),
                onTap: () {
                  final router = GoRouter.of(context);
                  Scaffold.of(context).closeDrawer();
                  router.go('/bookings');
                },
              ),
            SwitchListTile(
              secondary: const Icon(CupertinoIcons.moon),
              title: Text(t.darkMode),
              value: ref.watch(darkModeProvider),
              onChanged: (value) =>
                  ref.read(darkModeProvider.notifier).set(value),
            ),
            if (session != null) ...[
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
                leading: const LineIcon(LineIconShape.logout),
                iconColor: context.colors.danger,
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

// Photo, name and email. Without the profile only the person icon shows.
class _ProfileRow extends ConsumerWidget {
  const _ProfileRow({required this.session});

  final String session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider(session)).value;

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          ProfileAvatar(url: profile?.avatarUrl, radius: 34),
          const SizedBox(width: 12),
          if (profile != null)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    profile.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.colors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
