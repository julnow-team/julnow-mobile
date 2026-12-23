import 'package:julnow_mobile/features/auth/data/token_storage.dart';

// Token in memory instead of the device's secure storage
class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}
