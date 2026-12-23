import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';

// Saved when the user leaves Get Started
const startSeenKey = 'startSeen';

class StartScreen extends ConsumerWidget {
  const StartScreen({super.key});

  Future<void> _leave(
    BuildContext context,
    WidgetRef ref, {
    bool login = false,
  }) async {
    await ref.read(prefsProvider).setBool(startSeenKey, true);
    if (!context.mounted) return;
    // Home goes under Login, so back and a successful login both land there
    final router = GoRouter.of(context);
    router.go('/');
    if (login) router.push('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);

    // The design is light here, so the status bar icons are dark
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/start_background.png',
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(58, 24, 58, 40),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    Flexible(
                      flex: 4,
                      child: Image.asset('assets/images/start_logo.png'),
                    ),
                    const Spacer(flex: 2),
                    AppButton(
                      label: t.getStarted,
                      onPressed: () => _leave(context, ref),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          t.haveAccount,
                          style: const TextStyle(color: AppColors.background),
                        ),
                        TextButton(
                          onPressed: () => _leave(context, ref, login: true),
                          child: Text(
                            t.logIn,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
