import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../auth/presentation/session_provider.dart';
import '../../booking/presentation/booking_widgets.dart';
import '../../listing/presentation/listing_cover.dart';
import '../data/owner_listing.dart';
import 'listing_photo_controller.dart';
import 'photo_picker_provider.dart';

// The Add Photo box of the form and the photos under it
class ListingPhotoField extends ConsumerWidget {
  const ListingPhotoField({super.key, required this.controller});

  final ListingPhotoController controller;

  Future<void> _pick(WidgetRef ref) async {
    if (controller.room <= 0) return controller.fail('PHOTO_LIMIT');
    final List<Uint8List> picked;
    try {
      final files = await ref.read(photoPickerProvider)(controller.room);
      picked = [for (final file in files) await file.readAsBytes()];
    } on PlatformException {
      return controller.fail('PHOTO_PICK_FAILED');
    }
    if (picked.isNotEmpty) await controller.add(picked);
  }

  Future<void> _delete(BuildContext context, ListingPhoto photo) async {
    final t = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deletePhotoTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.photoDelete),
          ),
        ],
      ),
    );
    if (yes == true) await controller.delete(photo);
  }

  String _errorMessage(BuildContext context, Object error) {
    final t = AppLocalizations.of(context);
    return switch (error is ApiException ? error.code : null) {
      'PHOTO_TOO_LARGE' => t.photoTooLarge,
      'PHOTO_TYPE_INVALID' => t.photoWrongType,
      'PHOTO_LIMIT' => t.photoTooMany,
      'VALIDATION_FAILED' => t.photoBroken,
      'PHOTO_PICK_FAILED' => t.photoPickFailed,
      'LISTING_NOT_FOUND' => t.listingNotFound,
      'STATUS_INVALID' => t.listingStatusInvalid,
      _ => errorText(context, error),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final loggedIn = ref.watch(loggedInProvider);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final busy = controller.busy;
        final saved = controller.saved;
        final waiting = controller.waiting;
        var error = controller.error;
        // Old news once the user is logged in again
        if (loggedIn && error is ApiException && error.code == 'UNAUTHORIZED') {
          error = null;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AddBox(onTap: busy ? null : () => _pick(ref)),
            if (saved.isNotEmpty || waiting.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, photo) in saved.indexed)
                    _PhotoTile(
                      key: ValueKey(photo.id),
                      image: ListingCover(url: photo.url),
                      cover: index == 0,
                      onCover: busy ? null : () => controller.makeCover(photo),
                      onDelete: busy ? null : () => _delete(context, photo),
                    ),
                  for (final (index, bytes) in waiting.indexed)
                    _PhotoTile(
                      key: ObjectKey(bytes),
                      image: Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        cacheWidth: 270,
                        errorBuilder: (context, error, stack) =>
                            const ListingCover(url: null),
                      ),
                      cover: saved.isEmpty && index == 0,
                      uploading: busy,
                      notUploaded: controller.hasListing,
                      onCover: controller.hasListing || busy
                          ? null
                          : () => controller.makeWaitingCover(bytes),
                      onDelete: busy
                          ? null
                          : () => controller.removeWaiting(bytes),
                    ),
                ],
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage(context, error),
                style: TextStyle(color: context.colors.danger),
              ),
            ],
            if (controller.hasListing && waiting.isNotEmpty && !busy)
              TextButton(onPressed: controller.retry, child: Text(t.tryAgain)),
          ],
        );
      },
    );
  }
}

class _AddBox extends StatelessWidget {
  const _AddBox({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return CustomPaint(
      painter: _DashedBorder(context.colors.textMuted),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
          child: Column(
            children: [
              const Icon(CupertinoIcons.camera, size: 42),
              Text(t.addPhoto, style: boldStyle),
              const SizedBox(height: 4),
              Text(t.photoLimitHint, style: mutedStyle(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final box = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      );
    for (final line in box.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += 8) {
        canvas.drawPath(line.extractPath(at, at + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => color != oldDelegate.color;
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.image,
    required this.cover,
    required this.onCover,
    required this.onDelete,
    this.uploading = false,
    this.notUploaded = false,
  });

  final Widget image;
  final bool cover;
  final bool uploading;
  final bool notUploaded;
  final VoidCallback? onCover;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: context.colors.background.withValues(alpha: 0.7),
      foregroundColor: context.colors.textPrimary,
      minimumSize: const Size.square(32),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: 96,
        child: Stack(
          fit: StackFit.expand,
          children: [
            image,
            if (uploading)
              const Center(child: CircularProgressIndicator(strokeWidth: 2))
            else if (notUploaded)
              Center(
                child: Icon(
                  CupertinoIcons.exclamationmark_circle,
                  color: context.colors.warning,
                ),
              ),
            Positioned(
              top: 2,
              right: 2,
              child: IconButton(
                onPressed: onDelete,
                tooltip: t.photoDelete,
                style: buttonStyle,
                icon: const Icon(CupertinoIcons.xmark, size: 18),
              ),
            ),
            if (cover)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ColoredBox(
                  color: AppColors.primary,
                  child: Text(
                    t.photoCover,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              )
            else if (onCover != null)
              Positioned(
                left: 2,
                bottom: 2,
                child: IconButton(
                  onPressed: onCover,
                  tooltip: t.photoSetCover,
                  style: buttonStyle,
                  icon: const Icon(CupertinoIcons.star, size: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
