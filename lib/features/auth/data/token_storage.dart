import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

const _key = 'accessToken';

// The access token in secure storage. Nothing else is kept here.
class TokenStorage {
  TokenStorage([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on Exception {
      // Cannot be decrypted, for example after a reinstall: start as a guest
      await clear();
      return null;
    }
  }

  Future<void> save(String token) async {
    try {
      await _storage.write(key: _key, value: token);
    } on Exception {
      // Still logged in until the app closes
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on Exception {
      // Nothing more to do, the session is already cleared
    }
  }
}
