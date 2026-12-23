import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';

// Listing photo with a placeholder while loading, broken or missing
class ListingCover extends StatelessWidget {
  const ListingCover({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: Icon(Icons.image_outlined, size: 40, color: AppColors.textMuted),
      ),
    );
    if (url == null) return placeholder;

    return LayoutBuilder(
      builder: (context, constraints) => Image.network(
        photoUrl(url!),
        width: constraints.maxWidth,
        height: constraints.maxHeight,
        fit: BoxFit.cover,
        // Decode at screen size so large photos don't fill the memory
        cacheWidth:
            (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                .round(),
        frameBuilder: (context, child, frame, sync) =>
            sync || frame != null ? child : placeholder,
        errorBuilder: (context, error, stack) => placeholder,
      ),
    );
  }
}
