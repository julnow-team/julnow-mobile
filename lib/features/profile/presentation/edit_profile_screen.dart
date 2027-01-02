import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/presentation/auth_validators.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../../auth/presentation/session_provider.dart';
import '../data/profile.dart';
import '../data/profile_repository.dart';
import 'profile_error_text.dart';
import 'profile_photos.dart';
import 'profile_provider.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(t.editProfile)),
      body: session == null
          ? const SizedBox.shrink()
          : ref
                .watch(profileProvider(session))
                .when(
                  skipLoadingOnReload: true,
                  loading: () => const LoadingView(),
                  error: (error, stack) => ErrorView(
                    error: error,
                    onRetry: () => ref.invalidate(profileProvider(session)),
                  ),
                  data: (profile) =>
                      _ProfileForm(profile: profile, session: session),
                ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile, required this.session});

  final Profile profile;
  final String session;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _location = TextEditingController(text: widget.profile.location);
  late final _bio = TextEditingController(text: widget.profile.bio);

  bool _sending = false;
  bool _photoBusy = false;
  bool _submitted = false;
  Object? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _location, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _locationError(AppLocalizations t) {
    return _location.text.trim().length > 150 ? t.errorLocationLength : null;
  }

  String? _bioError(AppLocalizations t) {
    return _bio.text.trim().length > 500 ? t.errorBioLength : null;
  }

  // Empty is sent as null, the API rejects an empty phone
  String? _orNull(String value) => value.isEmpty ? null : value;

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
    });
    final invalid = [
      nameError(t, _name.text),
      phoneError(t, _phone.text),
      _locationError(t),
      _bioError(t),
    ].any((e) => e != null);
    if (invalid) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            fullName: _name.text.trim(),
            phone: _orNull(cleanPhone(_phone.text)),
            location: _orNull(_location.text.trim()),
            bio: _orNull(_bio.text.trim()),
          );
      if (!mounted) return;
      ref.invalidate(profileProvider(widget.session));
      messenger.showSnackBar(SnackBar(content: Text(t.profileSaved)));
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final error = _error;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfilePhotos(
              profile: widget.profile,
              session: widget.session,
              enabled: !_sending,
              onBusy: (busy) => setState(() => _photoBusy = busy),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: t.fullName,
                    controller: _name,
                    prefixIcon: CupertinoIcons.person,
                    textInputAction: TextInputAction.next,
                    enabled: !_sending,
                    errorText: _submitted ? nameError(t, _name.text) : null,
                  ),
                  const SizedBox(height: 12),
                  // The email is the login, it can't be changed
                  AppTextField(
                    label: t.email,
                    controller: _email,
                    prefixIcon: CupertinoIcons.mail,
                    enabled: false,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: t.phoneOptional,
                    controller: _phone,
                    prefixIcon: CupertinoIcons.phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    enabled: !_sending,
                    errorText: _submitted ? phoneError(t, _phone.text) : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: t.location,
                    controller: _location,
                    prefixIcon: CupertinoIcons.placemark,
                    textInputAction: TextInputAction.next,
                    enabled: !_sending,
                    errorText: _submitted ? _locationError(t) : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: t.fieldDescription,
                    controller: _bio,
                    maxLines: 5,
                    keyboardType: TextInputType.multiline,
                    enabled: !_sending,
                    errorText: _submitted ? _bioError(t) : null,
                  ),
                  const SizedBox(height: 24),
                  if (error != null)
                    FormError(profileErrorText(context, error)),
                  AppButton(
                    label: t.save,
                    loading: _sending,
                    onPressed: _photoBusy ? null : _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
