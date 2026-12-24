import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_provider.dart';
import '../data/wishlist_repository.dart';

class WishlistState {
  const WishlistState({
    this.ids = const {},
    this.removed = const {},
    this.saves = 0,
  });

  final Set<int> ids; // full hearts
  final Set<int> removed; // taken out here, the Favorite list hides them
  final int saves; // goes up after a new save, the Favorite list loads again
}

// The saved ids of the logged in user, empty for a guest.
// Built again on login and logout.
final wishlistProvider = NotifierProvider<Wishlist, WishlistState>(
  Wishlist.new,
);

class Wishlist extends Notifier<WishlistState> {
  String? _token;
  // A new login or logout, answers asked before it are dropped
  int _session = 0;

  final _saved = <int>{}; // as the server has them
  final _removed = <int>{};
  final _pending = <int, bool>{}; // last tap, not answered yet
  final _duringLoad = <int, bool>{}; // answered while the ids were loading
  bool _loading = false;
  bool _loaded = false;
  int _saves = 0;

  @override
  WishlistState build() {
    _token = ref.watch(sessionProvider.select((s) => s.value));
    _session++;
    _saved.clear();
    _removed.clear();
    _pending.clear();
    _duringLoad.clear();
    _loading = false;
    _loaded = false;
    _saves = 0;
    if (_token != null) Future.microtask(load);
    return const WishlistState();
  }

  bool _isOld(int session) =>
      !ref.mounted ||
      session != _session ||
      ref.read(sessionProvider).value != _token;

  // A failed load leaves the hearts empty until the next call
  Future<void> load() async {
    if (!ref.mounted || _token == null || _loading) return;
    final session = _session;
    _loading = true;
    _duringLoad.clear();
    try {
      final ids = await ref.read(wishlistRepositoryProvider).getIds();
      if (_isOld(session)) return;
      _saved
        ..clear()
        ..addAll(ids);
      _duringLoad.forEach(_apply);
      _removed.removeAll(_saved);
      _loaded = true;
      _publish();
    } catch (_) {
      // Nothing to show, a tap still works
    } finally {
      if (session == _session) _loading = false;
    }
  }

  Future<void> loadIfFailed() async {
    if (!_loaded) await load();
  }

  // The heart changes at once. Returns the error when it had to change back.
  // One request at a time for a listing, so the last tap wins.
  Future<Object?> toggle(int id) async {
    if (_token == null) return null;
    final sending = _pending.containsKey(id);
    _pending[id] = !state.ids.contains(id);
    _publish();
    if (sending) return null;

    final session = _session;
    final repository = ref.read(wishlistRepositoryProvider);
    while (true) {
      final save = _pending[id]!;
      try {
        await (save ? repository.save(id) : repository.remove(id));
      } catch (error) {
        if (_isOld(session)) return null;
        // Tapped again meanwhile, send that one
        if (_pending[id] != save) continue;
        _pending.remove(id);
        _publish();
        return error;
      }
      if (_isOld(session)) return null;
      if (save && !_saved.contains(id)) _saves++;
      _apply(id, save);
      if (_loading) _duringLoad[id] = save;
      final done = _pending[id] == save;
      if (done) _pending.remove(id);
      _publish();
      if (done) return null;
    }
  }

  void _apply(int id, bool save) {
    if (save) {
      _saved.add(id);
      _removed.remove(id);
    } else {
      _saved.remove(id);
      _removed.add(id);
    }
  }

  void _publish() {
    final ids = {..._saved};
    final removed = {..._removed};
    _pending.forEach((id, save) {
      (save ? ids : removed).add(id);
      (save ? removed : ids).remove(id);
    });
    state = WishlistState(ids: ids, removed: removed, saves: _saves);
  }
}
