import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/coming_soon.dart';
import '../data/auth_repository.dart';
import 'auth_error_text.dart';
import 'auth_validators.dart';
import 'auth_widgets.dart';
import 'session_provider.dart';

// Passed in memory only, the password is never saved
class VerifyArgs {
  const VerifyArgs({
    this.email,
    this.password,
    this.resendAfter = 0,
    this.sendCode = false,
  });

  final String? email; // null: ask for it
  final String? password; // null: ask for it
  final int resendAfter;
  final bool sendCode; // ask for a new code when the screen opens
}

class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key, this.args});

  final VerifyArgs? args;

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  late final VerifyArgs _args = widget.args ?? const VerifyArgs();
  late final _email = TextEditingController(text: _args.email);
  late final _password = TextEditingController(text: _args.password);
  final _code = TextEditingController();

  Timer? _timer;
  int _wait = 0; // seconds until "send code again" works
  bool _loading = false;
  bool _submitted = false;
  bool _sent = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _startWait(_args.resendAfter);
    if (_args.sendCode && _args.email != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _resend());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  void _startWait(int seconds) {
    _timer?.cancel();
    _wait = seconds;
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _wait--);
      if (_wait <= 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    final t = AppLocalizations.of(context);
    if (emailError(t, _email.text) != null) {
      setState(() => _submitted = true);
      return;
    }
    setState(() {
      _error = null;
      _sent = false;
    });
    try {
      final seconds = await ref
          .read(authRepositoryProvider)
          .resendOtp(_email.text.trim());
      if (!mounted) return;
      setState(() {
        _sent = true;
        _startWait(seconds);
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _startWait(e.retryAfter ?? 0);
      });
    }
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _sent = false;
      _error = null;
    });
    if (emailError(t, _email.text) != null ||
        _password.text.isEmpty ||
        _code.text.length != 6) {
      return;
    }

    setState(() => _loading = true);
    try {
      final token = await ref
          .read(authRepositoryProvider)
          .verifyOtp(
            email: _email.text.trim(),
            code: _code.text,
            password: _password.text,
          );
      await ref.read(sessionProvider.notifier).signIn(token);
      if (mounted) closeLoggedIn(context);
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
    final registerAgain =
        error is ApiException && error.code == 'PASSWORD_CHANGED';

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: Image.asset(
                  'assets/images/otp.png',
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                t.otpTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              if (_args.email != null) ...[
                Text(
                  t.otpSentTo,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.textMuted),
                ),
                Text(
                  _args.email!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.colors.accent,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ] else
                AppTextField(
                  label: t.email,
                  controller: _email,
                  prefixIcon: CupertinoIcons.mail,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _submitted ? emailError(t, _email.text) : null,
                ),
              if (_args.password == null) ...[
                const SizedBox(height: 8),
                AppTextField(
                  label: t.password,
                  controller: _password,
                  prefixIcon: CupertinoIcons.lock,
                  isPassword: true,
                  errorText: _submitted && _password.text.isEmpty
                      ? t.errorRequired
                      : null,
                ),
              ],
              const SizedBox(height: 16),
              Text(
                t.otpEnterCode,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              _CodeBoxes(controller: _code, onSubmitted: _submit),
              const SizedBox(height: 16),
              if (_submitted && _code.text.length != 6) FormError(t.errorCode),
              if (error != null) FormError(authErrorText(context, error)),
              if (_sent)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    t.otpSent,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colors.success),
                  ),
                ),
              if (registerAgain)
                AppButton(
                  label: t.registerAgain,
                  onPressed: () => context.pop(AuthResult.registerAgain),
                )
              else
                AppButton(
                  label: t.otpConfirm,
                  loading: _loading,
                  onPressed: _submit,
                ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _wait > 0 || _loading ? null : _resend,
                child: Text(_wait > 0 ? t.otpResendIn(_wait) : t.otpResend),
              ),
              const SizedBox(height: 8),
              Text(
                t.otpValidNote,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.textMuted),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _loading
                    ? null
                    : () => showComingSoon(
                        context,
                        icon: CupertinoIcons.question_circle,
                      ),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.accent,
                ),
                child: Text(t.needHelp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Six boxes drawn under one invisible text field, so paste and delete just work
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Stack(
        children: [
          Positioned.fill(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, child) {
                final code = controller.text;
                return Row(
                  children: [
                    for (var i = 0; i < 6; i++)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: i == code.length
                                  ? AppColors.primary
                                  : context.colors.textMuted,
                            ),
                          ),
                          child: Text(
                            i < code.length ? code[i] : '',
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              // Still read by screen readers
              alwaysIncludeSemantics: true,
              child: TextField(
                controller: controller,
                autofocus: true,
                expands: true,
                maxLines: null,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                onSubmitted: (_) => onSubmitted(),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).otpCode,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
