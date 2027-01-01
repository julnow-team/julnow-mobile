import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_palette.dart';

// Listing photo with a placeholder while loading, broken or missing
class ListingCover extends StatelessWidget {
  const ListingCover({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: context.colors.surface,
      child: Center(
        child: Icon(
          CupertinoIcons.photo,
          size: 40,
          color: context.colors.textMuted,
        ),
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
