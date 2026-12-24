import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';

// How the register and code screens close
enum AuthResult { loggedIn, registerAgain }

// Back to the screen that asked for login
void closeLoggedIn(BuildContext context) {
  if (context.canPop()) {
    context.pop(AuthResult.loggedIn);
  } else {
    context.go('/');
  }
}

// "JUL NOW" and the two title lines of Login and Register
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text.rich(
          TextSpan(
            text: 'JUL ',
            children: [
              TextSpan(
                text: 'NOW',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
          style: TextStyle(fontSize: 48, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class FormError extends StatelessWidget {
  const FormError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colors.danger),
      ),
    );
  }
}
