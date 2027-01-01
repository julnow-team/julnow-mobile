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
import 'session_provider.dart';
import 'verify_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _submitted = false;
  Object? _error;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
    });
    final login = _loginController.text.trim();
    final password = _passwordController.text;
    if (requiredError(t, login) != null || password.isEmpty) return;

    setState(() => _loading = true);
    try {
      final token = await ref
          .read(authRepositoryProvider)
          .login(login: login, password: password);
      await ref.read(sessionProvider.notifier).signIn(token);
      if (mounted) closeLoggedIn(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
      if (e.code == 'EMAIL_NOT_VERIFIED') {
        // A phone login has no email, the code screen asks for it
        await _open(
          '/verify',
          VerifyArgs(
            email: login.contains('@') ? login : null,
            password: password,
            sendCode: true,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(String path, [Object? extra]) async {
    final result = await context.push<AuthResult>(path, extra: extra);
    if (!mounted) return;
    if (result == AuthResult.loggedIn) closeLoggedIn(context);
    if (result == AuthResult.registerAgain) await _open('/register');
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
              AuthHeader(title: t.loginWelcome, subtitle: t.loginSubtitle),
              const SizedBox(height: 32),
              AppTextField(
                label: t.emailOrPhone,
                controller: _loginController,
                prefixIcon: CupertinoIcons.mail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                errorText: _submitted
                    ? requiredError(t, _loginController.text)
                    : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: t.password,
                controller: _passwordController,
                prefixIcon: CupertinoIcons.lock,
                isPassword: true,
                enabled: !_loading,
                onSubmitted: (_) => _submit(),
                errorText: _submitted && _passwordController.text.isEmpty
                    ? t.errorRequired
                    : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _loading
                      ? null
                      : () => showComingSoon(
                          context,
                          icon: CupertinoIcons.lock_rotation,
                        ),
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.accent,
                  ),
                  child: Text(t.forgotPassword),
                ),
              ),
              const SizedBox(height: 8),
              if (error != null) FormError(authErrorText(context, error)),
              AppButton(label: t.logIn, loading: _loading, onPressed: _submit),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(t.noAccount),
                  TextButton(
                    onPressed: _loading ? null : () => _open('/register'),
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
