import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import 'listing_cover.dart';

// Swipeable photos at the top of the detail screen, with the "1/5" counter
class ListingPhotos extends StatefulWidget {
  const ListingPhotos({super.key, required this.urls});

  final List<String> urls;

  static const aspectRatio = 440 / 340;

  @override
  State<ListingPhotos> createState() => _ListingPhotosState();
}

class _ListingPhotosState extends State<ListingPhotos> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child: AspectRatio(
        aspectRatio: ListingPhotos.aspectRatio,
        child: urls.isEmpty
            ? const ListingCover(url: null)
            : Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: urls.length,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (context, index) =>
                        ListingCover(url: urls[index]),
                  ),
                  // In the middle, so the buttons at the top never cover it
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 12,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.colors.background.withValues(
                            alpha: 0.7,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            // The list can get shorter after a refresh
                            '${_index.clamp(0, urls.length - 1) + 1}/${urls.length}',
                            style: TextStyle(
                              color: context.colors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
