import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/features/auth/data/token_storage.dart';

// A broken keystore: reading fails, the rest works
class BrokenStorage extends Fake implements FlutterSecureStorage {
  final List<String> deleted = [];

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw PlatformException(code: 'BadPaddingException');
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deleted.add(key);
  }
}

void main() {
  test('save, read, clear', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final storage = TokenStorage();

    await storage.save('abc');
    expect(await TokenStorage().read(), 'abc');

    await storage.clear();
    expect(await storage.read(), isNull);
  });

  test('a read error means guest and clears the value', () async {
    final broken = BrokenStorage();

    expect(await TokenStorage(broken).read(), isNull);
    expect(broken.deleted, ['accessToken']);
  });
}
