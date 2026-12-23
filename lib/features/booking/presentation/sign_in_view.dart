import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/presentation/auth_widgets.dart';

// What a guest sees instead of bookings
class SignInView extends StatelessWidget {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [AppColors.deepPurple, AppColors.background],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.surface,
                child: Icon(
                  Icons.calendar_month_outlined,
                  size: 40,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                t.signInBookingTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                t.signInBookingHint,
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
                      foregroundColor: AppColors.primaryLight,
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
