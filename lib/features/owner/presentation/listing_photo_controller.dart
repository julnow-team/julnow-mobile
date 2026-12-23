import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/owner_listing.dart';
import '../data/owner_listing_repository.dart';

// The photos of the form: the saved ones, then the ones not uploaded yet
class ListingPhotoController extends ChangeNotifier {
  ListingPhotoController(
    this._repository, {
    this._listingId,
    this.saved = const [],
    this.onServerChange,
  });

  static const maxPhotos = 10;
  static const maxBytes = 10 * 1024 * 1024;

  final OwnerListingRepository _repository;
  // The lists and pages that show this listing are out of date
  final VoidCallback? onServerChange;

  int? _listingId; // null until a new listing is made
  List<ListingPhoto> saved;
  final List<Uint8List> waiting = [];
  bool busy = false;
  Object? error;
  bool _disposed = false;

  bool get hasListing => _listingId != null;
  int get room => maxPhotos - saved.length - waiting.length;

  // Takes what fits the API limits, a saved listing uploads at once
  Future<void> add(List<Uint8List> picked) async {
    error = null;
    for (final bytes in picked) {
      final code = room <= 0 ? 'PHOTO_LIMIT' : _check(bytes);
      if (code == null) {
        waiting.add(bytes);
      } else {
        error = ApiException(code: code);
      }
    }
    notifyListeners();
    if (hasListing) await _upload();
  }

  void fail(String code) {
    error = ApiException(code: code);
    notifyListeners();
  }

  // Also the Try again button
  Future<void> retry() {
    error = null;
    return _upload();
  }

  Future<void> uploadTo(int listingId) {
    _listingId = listingId;
    return retry();
  }

  void removeWaiting(Uint8List bytes) {
    waiting.remove(bytes);
    error = null;
    notifyListeners();
  }

  // Before the listing exists the order is only on the phone
  void makeWaitingCover(Uint8List bytes) {
    waiting
      ..remove(bytes)
      ..insert(0, bytes);
    notifyListeners();
  }

  Future<void> delete(ListingPhoto photo) {
    return _change(() => _repository.deletePhoto(_listingId!, photo.id));
  }

  Future<void> makeCover(ListingPhoto cover) {
    final ids = [
      cover.id,
      for (final photo in saved)
        if (photo.id != cover.id) photo.id,
    ];
    return _change(() => _repository.orderPhotos(_listingId!, ids));
  }

  // One after the other, the ones that worked are kept
  Future<void> _upload() async {
    final id = _listingId;
    if (id == null || busy || waiting.isEmpty) return;
    busy = true;
    notifyListeners();

    var changed = false;
    for (final bytes in [...waiting]) {
      if (_disposed) return;
      try {
        saved = await _repository.uploadPhoto(id, bytes);
        waiting.remove(bytes);
        changed = true;
      } catch (e) {
        final code = e is ApiException ? e.code : null;
        // No answer: it is saved when the server has one photo more
        if (code == OwnerListingRepository.noAnswer) {
          final before = saved.length;
          await _load();
          if (saved.length > before) {
            waiting.remove(bytes);
            changed = true;
            continue;
          }
          error = const ApiException(code: ApiException.networkError);
          break;
        }
        error = e;
        if (code == 'STATUS_INVALID' || code == 'LISTING_NOT_FOUND') {
          changed = true;
        }
        // A problem with this file only, the next one can still work
        if (code != 'PHOTO_TOO_LARGE' &&
            code != 'PHOTO_TYPE_INVALID' &&
            code != 'VALIDATION_FAILED') {
          break;
        }
      }
      notifyListeners();
    }

    busy = false;
    if (_disposed) return;
    if (changed) onServerChange?.call();
    notifyListeners();
  }

  Future<void> _change(Future<List<ListingPhoto>> Function() call) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      saved = await call();
    } catch (e) {
      final code = e is ApiException ? e.code : null;
      // The list here is old, loading it again is enough
      if (code != 'PHOTO_NOT_FOUND' && code != 'VALIDATION_FAILED') error = e;
      await _load();
    }
    busy = false;
    if (_disposed) return;
    onServerChange?.call();
    notifyListeners();
  }

  Future<void> _load() async {
    try {
      saved = (await _repository.getOne(_listingId!)).photos;
    } on ApiException {
      // Keep what we have, the first error is on screen
    }
  }

  // The server checks the content too, this saves an upload
  String? _check(Uint8List bytes) {
    bool startsWith(List<int> head) =>
        bytes.length >= head.length &&
        listEquals(bytes.sublist(0, head.length), head);

    if (!startsWith([0xFF, 0xD8, 0xFF]) &&
        !startsWith([0x89, 0x50, 0x4E, 0x47])) {
      return 'PHOTO_TYPE_INVALID';
    }
    return bytes.length > maxBytes ? 'PHOTO_TOO_LARGE' : null;
  }

  @override
  void notifyListeners() {
    // A call can end after the screen is closed
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
