import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_client.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';
import 'package:julnow_mobile/features/auth/presentation/session_provider.dart';
import 'package:julnow_mobile/features/wishlist/data/wishlist_repository.dart';
import 'package:julnow_mobile/features/wishlist/presentation/wishlist_provider.dart';

import '../../helpers/fake_token_storage.dart';
import '../../helpers/wishlist.dart';

late ProviderContainer container;
late FakeWishlistRepository repository;

const failed = ApiException(code: ApiException.networkError);

Future<void> settle() => Future<void>.delayed(Duration.zero);

Set<int> ids() => container.read(wishlistProvider).ids;

Wishlist wishlist() => container.read(wishlistProvider.notifier);

Future<void> start({String? token = 'a'}) async {
  container = ProviderContainer(
    overrides: [
      dioProvider.overrideWithValue(Dio()),
      tokenStorageProvider.overrideWithValue(FakeTokenStorage(token)),
      wishlistRepositoryProvider.overrideWithValue(repository),
    ],
    retry: (retryCount, error) => null,
  );
  addTearDown(container.dispose);
  container.listen(wishlistProvider, (_, _) {});
  await container.read(sessionProvider.future);
  await settle();
}

void main() {
  setUp(() => repository = FakeWishlistRepository());

  test('a guest has no ids and sends nothing', () async {
    await start(token: null);

    expect(await wishlist().toggle(31), isNull);
    expect(ids(), isEmpty);
    expect(repository.calls, isEmpty);
  });

  test('a saved session loads the ids once', () async {
    repository.ids = () async => {31, 12};
    await start();

    expect(ids(), {31, 12});
    expect(repository.calls, ['ids']);
  });

  test('login loads the ids, logout clears them', () async {
    repository.ids = () async => {31};
    await start(token: null);

    await container.read(sessionProvider.notifier).signIn('a');
    await settle();
    expect(ids(), {31});

    await container.read(sessionProvider.notifier).signOut();
    await settle();
    expect(ids(), isEmpty);
  });

  test('ids that answer after another login are dropped', () async {
    final old = Completer<Set<int>>();
    repository.ids = () => old.future;
    await start();

    repository.ids = () async => {2};
    final session = container.read(sessionProvider.notifier);
    await session.signOut();
    await session.signIn('b');
    await settle();
    old.complete({1});
    await settle();

    expect(ids(), {2});
  });

  test('ids that answer after logout are dropped', () async {
    final old = Completer<Set<int>>();
    repository.ids = () => old.future;
    await start();

    await container.read(sessionProvider.notifier).signOut();
    old.complete({1});
    await settle();

    expect(ids(), isEmpty);
  });

  test('a tap answered after logout changes and sends nothing', () async {
    await start();
    final tap = wishlist().toggle(31);
    // Tapped again, so there would be a second call
    unawaited(wishlist().toggle(31));

    await container.read(sessionProvider.notifier).signOut();
    await settle();
    repository.waiting.single.completeError(failed);

    expect(await tap, isNull);
    expect(ids(), isEmpty);
    expect(repository.calls, ['ids', 'PUT 31']);
  });

  test('the heart changes before the answer', () async {
    await start();

    final tap = wishlist().toggle(31);
    expect(ids(), {31});

    repository.waiting.single.complete();
    expect(await tap, isNull);
    expect(ids(), {31});
    expect(container.read(wishlistProvider).saves, 1);
  });

  test('two fast taps end in the last state, one call at a time', () async {
    await start();

    final first = wishlist().toggle(31);
    await wishlist().toggle(31);
    expect(ids(), isEmpty);
    expect(repository.calls, ['ids', 'PUT 31']);

    repository.waiting[0].complete();
    await settle();
    expect(ids(), isEmpty);
    expect(repository.calls.last, 'DELETE 31');

    repository.waiting[1].complete();
    expect(await first, isNull);
    expect(ids(), isEmpty);
    expect(container.read(wishlistProvider).removed, {31});
  });

  test('a failed first call still sends the last tap', () async {
    await start();

    final first = wishlist().toggle(31);
    await wishlist().toggle(31);
    repository.waiting[0].completeError(failed);
    await settle();
    repository.waiting[1].complete();

    expect(await first, isNull);
    expect(repository.calls, ['ids', 'PUT 31', 'DELETE 31']);
    expect(ids(), isEmpty);
  });

  test('an error undoes only that listing', () async {
    repository.ids = () async => {12};
    await start();

    final save = wishlist().toggle(31);
    final remove = wishlist().toggle(12);
    expect(ids(), {31});

    repository.waiting[1].complete();
    repository.waiting[0].completeError(failed);

    expect(await save, failed);
    expect(await remove, isNull);
    expect(ids(), isEmpty);
  });

  test('a failed remove fills the heart again', () async {
    repository.ids = () async => {31};
    await start();

    final tap = wishlist().toggle(31);
    expect(container.read(wishlistProvider).removed, {31});
    repository.waiting.single.completeError(failed);

    expect(await tap, failed);
    expect(ids(), {31});
    expect(container.read(wishlistProvider).removed, isEmpty);
  });

  test('a tap while the ids load is kept', () async {
    final loading = Completer<Set<int>>();
    repository.ids = () => loading.future;
    await start();

    final tap = wishlist().toggle(31);
    repository.waiting.single.complete();
    await tap;
    // Asked before the save, so it does not have it
    loading.complete({12});
    await settle();

    expect(ids(), {12, 31});
  });

  test('a failed ids load is asked again', () async {
    repository.ids = () async => throw failed;
    await start();
    expect(ids(), isEmpty);

    repository.ids = () async => {31};
    await wishlist().loadIfFailed();

    expect(ids(), {31});
  });
}
