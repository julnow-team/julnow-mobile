import 'dart:convert';

// The role claim of the access token: TENANT or OWNER.
// Only for what the app shows, the server checks the rights.
String? tokenRole(String? token) {
  final parts = token?.split('.');
  if (parts == null || parts.length != 3) return null;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final claims = jsonDecode(payload);
    final role = claims is Map ? claims['role'] : null;
    return role is String ? role : null;
  } on FormatException {
    return null;
  }
}
