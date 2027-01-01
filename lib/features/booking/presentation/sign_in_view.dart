import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/presentation/auth_widgets.dart';

// What a guest sees instead of bookings, or of another tab when given texts
class SignInView extends StatelessWidget {
  const SignInView({
    super.key,
    this.icon = CupertinoIcons.calendar,
    this.title,
    this.hint,
  });

  final IconData icon;
  final String? title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          32,
          32,
          32,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [context.colors.fill, context.colors.background],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: context.colors.surface,
                child: Icon(icon, size: 40, color: context.colors.accent),
              ),
              const SizedBox(height: 24),
              Text(
                title ?? t.signInBookingTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                hint ?? t.signInBookingHint,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 240,
                child: AppButton(
                  label: t.logIn,
                  onPressed: () => context.push<AuthResult>('/login'),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(t.noAccount, style: const TextStyle(fontSize: 14)),
                  TextButton(
                    onPressed: () => context.push<AuthResult>('/register'),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.accent,
                    ),
                    child: Text(t.register),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
