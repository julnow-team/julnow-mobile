import 'package:flutter_riverpod/flutter_riverpod.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

// Keeps the access token in memory only, so a restart logs the user out.
// Change this class when we have secure storage.
class TokenStorage {
  String? _token;

  Future<String?> read() async => _token;

  Future<void> save(String token) async => _token = token;

  Future<void> clear() async => _token = null;
}
