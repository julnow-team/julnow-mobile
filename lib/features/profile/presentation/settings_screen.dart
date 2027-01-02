import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/coming_soon.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/line_icon.dart';
import '../../auth/presentation/session_provider.dart';
import '../../owner/presentation/owner_mode_provider.dart';
import 'delete_account_dialog.dart';
import 'profile_header.dart';

// Setting screen from Figma
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final colors = context.colors;
    final session = ref.watch(sessionProvider).value;
    final isOwner = ref.watch(isOwnerProvider);
    final language = ref.watch(localeProvider).languageCode;

    Future<void> logOut() async {
      final router = GoRouter.of(context);
      final notifier = ref.read(sessionProvider.notifier);
      await ref.read(ownerModeProvider.notifier).set(false);
      await notifier.signOut();
      router.go('/');
    }

    Future<void> deleteAccount() async {
      final router = GoRouter.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final notifier = ref.read(sessionProvider.notifier);
      final mode = ref.read(ownerModeProvider.notifier);
      final deleted = await showDialog<bool>(
        context: context,
        builder: (context) => const DeleteAccountDialog(),
      );
      if (deleted != true) return;
      await mode.set(false);
      await notifier.signOut();
      router.go('/');
      messenger.showSnackBar(SnackBar(content: Text(t.accountDeleted)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (session != null) ...[
            ProfileHeader(session: session),
            _SectionTitle(t.accountSection),
            _Group(
              children: [
                ListTile(
                  leading: const Icon(CupertinoIcons.person),
                  title: Text(t.personalInfo),
                  trailing: const Icon(CupertinoIcons.chevron_right),
                  onTap: () => context.push('/profile/edit'),
                ),
                if (isOwner)
                  ListTile(
                    leading: const Icon(CupertinoIcons.creditcard),
                    title: Text(t.paymentMethods),
                    trailing: const Icon(CupertinoIcons.chevron_right),
                    onTap: () => context.push('/payment-methods'),
                  ),
              ],
            ),
            if (!isOwner) ...[
              const SizedBox(height: 8),
              Center(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/plans'),
                  icon: const Icon(CupertinoIcons.briefcase),
                  label: Text(t.upgradeToBusiness),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.accent,
                  ),
                ),
              ),
            ],
          ] else
            _Group(
              children: [
                ListTile(
                  leading: const Icon(CupertinoIcons.square_arrow_right),
                  title: Text(t.logIn),
                  trailing: const Icon(CupertinoIcons.chevron_right),
                  onTap: () => context.push('/login'),
                ),
              ],
            ),
          _SectionTitle(t.preferenceSection),
          _Group(
            children: [
              // A row and not a switch, there is nothing to switch yet
              ListTile(
                leading: const Icon(CupertinoIcons.bell),
                title: Text(t.notifications),
                trailing: const Icon(CupertinoIcons.chevron_right),
                onTap: () => showComingSoon(context, icon: CupertinoIcons.bell),
              ),
              ListTile(
                leading: const Icon(CupertinoIcons.globe),
                title: Text(t.language),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(languageNames[language]!),
                    const LanguageButton(),
                  ],
                ),
              ),
              // Prices are USD in every API, there is no rate to convert with
              ListTile(
                leading: const Icon(CupertinoIcons.money_dollar_circle),
                title: Text(t.currency),
                trailing: const Text('USD'),
              ),
              SwitchListTile(
                secondary: const Icon(CupertinoIcons.moon),
                title: Text(t.darkMode),
                value: ref.watch(darkModeProvider),
                onChanged: (value) =>
                    ref.read(darkModeProvider.notifier).set(value),
              ),
            ],
          ),
          _SectionTitle(t.supportSection),
          _Group(
            children: [
              ListTile(
                leading: const Icon(CupertinoIcons.question_circle),
                title: Text(t.helpCenter),
                trailing: const Icon(CupertinoIcons.chevron_right),
                onTap: () => showComingSoon(
                  context,
                  icon: CupertinoIcons.question_circle,
                ),
              ),
              ListTile(
                leading: const Icon(CupertinoIcons.doc_text),
                title: Text(t.termsPrivacy),
                trailing: const Icon(CupertinoIcons.chevron_right),
                onTap: () =>
                    showComingSoon(context, icon: CupertinoIcons.doc_text),
              ),
            ],
          ),
          if (session != null) ...[
            const SizedBox(height: 16),
            _Group(
              children: [
                ListTile(
                  leading: const LineIcon(LineIconShape.logout),
                  title: Text(t.logOut),
                  onTap: logOut,
                ),
                ListTile(
                  leading: Icon(CupertinoIcons.trash, color: colors.danger),
                  title: Text(
                    t.deleteAccount,
                    style: TextStyle(color: colors.danger),
                  ),
                  onTap: deleteAccount,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }
}

// Rounded box around a few rows
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
