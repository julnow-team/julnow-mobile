import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/error_text.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../auth/presentation/session_provider.dart';
import '../../booking/presentation/book_now_bar.dart';
import 'wishlist_provider.dart';

// Round button on a photo
ButtonStyle photoButtonStyle(BuildContext context, double size) {
  return IconButton.styleFrom(
    fixedSize: Size.square(size),
    minimumSize: Size.square(size),
    foregroundColor: context.colors.textPrimary,
    backgroundColor: context.colors.background.withValues(alpha: 0.7),
  );
}

// Round heart on a photo. A guest goes to Login.
class HeartButton extends ConsumerWidget {
  const HeartButton({super.key, required this.listingId, this.size = 40});

  final int listingId;
  final double size;

  Future<void> _tap(BuildContext context, WidgetRef ref) async {
    if (!ref.read(loggedInProvider)) {
      await askLogin(context);
      return;
    }
    // Taken now, the card can be gone when the answer comes
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final rootContext = messenger.context;

    final error = await ref.read(wishlistProvider.notifier).toggle(listingId);
    if (error == null || !rootContext.mounted) return;

    final gone = error is ApiException && error.code == 'LISTING_NOT_FOUND';
    messenger.showSnackBar(
      SnackBar(
        content: Text(gone ? t.detailGone : errorText(rootContext, error)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final saved = ref.watch(
      wishlistProvider.select((s) => s.ids.contains(listingId)),
    );

    return IconButton(
      onPressed: () => _tap(context, ref),
      tooltip: saved ? t.wishlistRemove : t.wishlistAdd,
      padding: EdgeInsets.zero,
      iconSize: size * 0.6,
      icon: saved
          ? const Icon(CupertinoIcons.heart_fill, color: AppColors.heart)
          : const Icon(CupertinoIcons.heart),
      style: photoButtonStyle(context, size),
    );
  }
}
