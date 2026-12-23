import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/router/app_router.dart';
import '../data/auth_interceptor.dart';
import '../data/token_role.dart';
import '../data/token_storage.dart';

// The access token, null = guest
final sessionProvider = AsyncNotifierProvider<Session, String?>(Session.new);

// What screens watch
final loggedInProvider = Provider<bool>((ref) {
  return ref.watch(sessionProvider).value != null;
});

final isOwnerProvider = Provider<bool>((ref) {
  return tokenRole(ref.watch(sessionProvider).value) == 'OWNER';
});

class Session extends AsyncNotifier<String?> {
  @override
  Future<String?> build() {
    final dio = ref.watch(dioProvider);
    final interceptor = AuthInterceptor(
      token: () => state.value,
      onExpired: () => unawaited(_expire()),
    );
    dio.interceptors.add(interceptor);
    ref.onDispose(() => dio.interceptors.remove(interceptor));

    return ref.watch(tokenStorageProvider).read();
  }

  Future<void> signIn(String token) async {
    await ref.read(tokenStorageProvider).save(token);
    state = AsyncData(token);
  }

  Future<void> signOut() async {
    state = const AsyncData(null);
    await ref.read(tokenStorageProvider).clear();
  }

  // There is no refresh token, so the user logs in again
  Future<void> _expire() async {
    await signOut();
    unawaited(ref.read(routerProvider).push('/login'));
  }
}
