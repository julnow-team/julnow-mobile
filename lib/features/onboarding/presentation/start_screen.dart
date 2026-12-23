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

    final statusBar = MediaQuery.paddingOf(context).top;

    // The status bar is over both navy and white, so it gets a navy shade
    // and light icons. The other screens set their own style in the AppBar.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/start_background.png',
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: statusBar * 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.background.withValues(alpha: 0.8),
                      AppColors.background.withValues(alpha: 0.8),
                      AppColors.background.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.5, 1],
                  ),
                ),
              ),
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
