import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_palette.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../../owner/presentation/photo_picker_provider.dart';
import '../data/profile.dart';
import '../data/profile_repository.dart';
import 'profile_avatar.dart';
import 'profile_error_text.dart';
import 'profile_provider.dart';

// Cover with the round profile photo on top of Edit profile.
// A new photo is saved at once, not with the Save button.
class ProfilePhotos extends ConsumerStatefulWidget {
  const ProfilePhotos({
    super.key,
    required this.profile,
    required this.session,
    required this.enabled,
    required this.onBusy,
  });

  final Profile profile;
  final String session;
  final bool enabled;
  final ValueChanged<bool> onBusy;

  @override
  ConsumerState<ProfilePhotos> createState() => _ProfilePhotosState();
}

class _ProfilePhotosState extends ConsumerState<ProfilePhotos> {
  static const _coverHeight = 168.0;
  static const _radius = 66.0;

  // Shown while it uploads and after, so the photo does not blink
  final Map<ProfilePhoto, Uint8List> _picked = {};
  ProfilePhoto? _busy;
  bool _picking = false; // the gallery opens only once
  bool _unsure = false; // no answer, and the check failed too
  Object? _error;

  Future<void> _change(ProfilePhoto photo) async {
    if (widget.profile.photo(photo) == null) return _pick(photo);

    final t = AppLocalizations.of(context);
    final remove = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: context.colors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(CupertinoIcons.photo_on_rectangle),
              title: Text(t.choosePhoto),
              onTap: () => Navigator.pop(context, false),
            ),
            ListTile(
              leading: Icon(CupertinoIcons.trash, color: context.colors.danger),
              title: Text(
                t.removePhoto,
                style: TextStyle(color: context.colors.danger),
              ),
              onTap: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (remove == null || !mounted) return;
    if (!remove) return _pick(photo);
    await _send(photo, (repository) => repository.removePhoto(photo));
  }

  Future<void> _pick(ProfilePhoto photo) async {
    if (_picking) return;
    _picking = true;
    final Uint8List bytes;
    try {
      final files = await ref.read(photoPickerProvider)(1);
      if (files.isEmpty) return;
      bytes = await files.first.readAsBytes();
    } catch (e) {
      if (!mounted) return;
      // The gallery did not open, or the picked file can't be read
      final code = e is PlatformException
          ? 'PHOTO_PICK_FAILED'
          : 'VALIDATION_FAILED';
      setState(() => _error = ApiException(code: code));
      return;
    } finally {
      _picking = false;
    }
    if (!mounted) return;
    await _send(
      photo,
      (repository) => repository.savePhoto(photo, bytes),
      picked: bytes,
    );
  }

  Future<void> _send(
    ProfilePhoto photo,
    Future<Profile> Function(ProfileRepository repository) call, {
    Uint8List? picked,
  }) async {
    // Still there when the user leaves during the upload
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(profileRepositoryProvider);
    final provider = profileProvider(widget.session);
    var before = widget.profile.photo(photo);
    setState(() {
      _busy = photo;
      _error = null;
      if (picked != null) _picked[photo] = picked;
    });
    widget.onBusy(true);

    Profile? profile;
    Object? error;
    try {
      if (_unsure) {
        profile = await repository.getProfile();
        before = profile.photo(photo);
        _unsure = false;
      }
      profile = await call(repository);
    } catch (e) {
      error = e;
      if (e is ApiException && e.code == ProfileRepository.noAnswer) {
        _unsure = true;
        try {
          profile = await repository.getProfile();
          _unsure = false;
          if (profile.photo(photo) != before) error = null;
        } catch (_) {
          // The first error is on screen
        }
      }
    }

    if (!mounted) {
      container.invalidate(provider);
      return;
    }
    if (profile != null) ref.read(provider.notifier).replace(profile);
    setState(() {
      _busy = null;
      _error = error;
      if (error != null || picked == null) _picked.remove(photo);
    });
    widget.onBusy(false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final colors = context.colors;
    final error = _error;
    final canChange = widget.enabled && _busy == null;
    final avatar = _picked[ProfilePhoto.avatar];
    VoidCallback? onChange(ProfilePhoto photo) =>
        canChange ? () => _change(photo) : null;

    return Column(
      children: [
        SizedBox(
          height: _coverHeight + _radius,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              SizedBox(
                height: _coverHeight,
                width: double.infinity,
                child: GestureDetector(
                  onTap: onChange(ProfilePhoto.cover),
                  excludeFromSemantics: true,
                  child: _cover(),
                ),
              ),
              if (_busy == ProfilePhoto.cover)
                SizedBox(
                  height: _coverHeight,
                  child: _Uploading(label: t.changeCoverPhoto),
                ),
              Positioned(
                right: 12,
                top: _coverHeight - 60,
                child: _CameraButton(
                  tooltip: t.changeCoverPhoto,
                  onPressed: onChange(ProfilePhoto.cover),
                ),
              ),
              Positioned(
                bottom: 0,
                child: SizedBox(
                  width: _radius * 2 + 16,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      GestureDetector(
                        onTap: onChange(ProfilePhoto.avatar),
                        excludeFromSemantics: true,
                        child: CircleAvatar(
                          radius: _radius,
                          backgroundColor: colors.background,
                          child: avatar == null
                              ? ProfileAvatar(
                                  url: widget.profile.avatarUrl,
                                  radius: _radius - 4,
                                )
                              : CircleAvatar(
                                  radius: _radius - 4,
                                  foregroundImage: MemoryImage(avatar),
                                  onForegroundImageError: (error, stack) {},
                                ),
                        ),
                      ),
                      if (_busy == ProfilePhoto.avatar)
                        _Uploading(label: t.changeProfilePhoto),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: _CameraButton(
                          tooltip: t.changeProfilePhoto,
                          onPressed: onChange(ProfilePhoto.avatar),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: FormError(profilePhotoErrorText(context, error)),
          ),
      ],
    );
  }

  Widget _cover() {
    final picked = _picked[ProfilePhoto.cover];
    final url = widget.profile.coverUrl;
    final banner = Image.asset(
      'assets/images/settings_banner.png',
      fit: BoxFit.cover,
    );
    if (picked != null) {
      return Image.memory(
        picked,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => banner,
      );
    }
    if (url == null) return banner;
    return Image.network(
      photoUrl(url),
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, sync) =>
          sync || frame != null ? child : banner,
      errorBuilder: (context, error, stack) => banner,
    );
  }
}

class _Uploading extends StatelessWidget {
  const _Uploading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircleAvatar(
        radius: 22,
        backgroundColor: Colors.black54,
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
            semanticsLabel: label,
          ),
        ),
      ),
    );
  }
}

class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: colors.surface,
        disabledBackgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        disabledForegroundColor: colors.textMuted,
        side: BorderSide(color: colors.border),
        fixedSize: const Size.square(36),
        minimumSize: const Size.square(36),
        padding: EdgeInsets.zero,
      ),
      icon: const Icon(CupertinoIcons.camera, size: 18),
    );
  }
}
