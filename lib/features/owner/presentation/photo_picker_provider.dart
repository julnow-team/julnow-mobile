import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// Opens the gallery, the tests replace it
final photoPickerProvider = Provider<Future<List<XFile>> Function(int limit)>((
  ref,
) {
  return (limit) async {
    final picker = ImagePicker();
    // The server keeps 2048 px at most, so resize before the upload
    const size = 2048.0;
    const quality = 85;
    // The multi picker needs a limit of 2 or more
    if (limit < 2) {
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: size,
        maxHeight: size,
        imageQuality: quality,
      );
      return [?file];
    }
    return picker.pickMultiImage(
      limit: limit,
      maxWidth: size,
      maxHeight: size,
      imageQuality: quality,
    );
  };
});
