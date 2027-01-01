import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/coming_soon.dart';
import '../data/auth_repository.dart';
import 'auth_error_text.dart';
import 'auth_validators.dart';
import 'auth_widgets.dart';
import 'verify_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  bool _submitted = false;
  Object? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _confirmError(AppLocalizations t) {
    return _confirm.text == _password.text ? null : t.errorPasswordMatch;
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
    });
    final invalid = [
      nameError(t, _name.text),
      emailError(t, _email.text),
      phoneError(t, _phone.text),
      newPasswordError(t, _password.text),
      _confirmError(t),
    ].any((e) => e != null);
    if (invalid) return;

    final email = _email.text.trim();
    final phone = cleanPhone(_phone.text);
    setState(() => _loading = true);
    try {
      final resendAfter = await ref
          .read(authRepositoryProvider)
          .register(
            fullName: _name.text.trim(),
            email: email,
            phone: phone.isEmpty ? null : phone,
            password: _password.text,
          );
      if (!mounted) return;
      final result = await context.push<AuthResult>(
        '/verify',
        extra: VerifyArgs(
          email: email,
          password: _password.text,
          resendAfter: resendAfter,
        ),
      );
      if (mounted && result == AuthResult.loggedIn) closeLoggedIn(context);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final error = _error;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(title: t.registerTitle, subtitle: t.registerSubtitle),
              const SizedBox(height: 32),
              AppTextField(
                label: t.fullName,
                controller: _name,
                prefixIcon: CupertinoIcons.person,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                errorText: _submitted ? nameError(t, _name.text) : null,
              ),
              const SizedBox(height: 8),
              AppTextField(
                label: t.email,
                controller: _email,
                prefixIcon: CupertinoIcons.mail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                errorText: _submitted ? emailError(t, _email.text) : null,
              ),
              const SizedBox(height: 8),
              AppTextField(
                label: t.phoneOptional,
                controller: _phone,
                prefixIcon: CupertinoIcons.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                errorText: _submitted ? phoneError(t, _phone.text) : null,
              ),
              const SizedBox(height: 8),
              AppTextField(
                label: t.password,
                controller: _password,
                prefixIcon: CupertinoIcons.lock,
                isPassword: true,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                errorText: _submitted
                    ? newPasswordError(t, _password.text)
                    : null,
              ),
              const SizedBox(height: 8),
              AppTextField(
                label: t.confirmPassword,
                controller: _confirm,
                prefixIcon: CupertinoIcons.lock,
                isPassword: true,
                enabled: !_loading,
                onSubmitted: (_) => _submit(),
                errorText: _submitted ? _confirmError(t) : null,
              ),
              const SizedBox(height: 24),
              if (error != null) FormError(authErrorText(context, error)),
              AppButton(
                label: t.register,
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 24),
              Text(t.agreeTerms, textAlign: TextAlign.center),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => showComingSoon(
                            context,
                            icon: CupertinoIcons.doc_text,
                          ),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.accent,
                    ),
                    child: Text(t.termsOfService),
                  ),
                  const Text('|'),
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => showComingSoon(
                            context,
                            icon: CupertinoIcons.lock_shield,
                          ),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.accent,
                    ),
                    child: Text(t.privacyPolicy),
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
