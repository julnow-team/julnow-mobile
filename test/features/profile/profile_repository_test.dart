import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/core/network/api_exception.dart';
import 'package:julnow_mobile/features/profile/data/profile_repository.dart';

import '../../helpers/fake_adapter.dart';

const body =
    '{"id": 12, "fullName": "Sok Dara", "email": "dara@example.com", '
    '"phone": null, "role": "TENANT", "location": "Phnom Penh", "bio": null}';

ProfileRepository repository(FakeAdapter adapter) {
  return ProfileRepository(Dio()..httpClientAdapter = adapter);
}

Matcher apiError(String code) {
  return throwsA(isA<ApiException>().having((e) => e.code, 'code', code));
}

void main() {
  test('reads the profile', () async {
    final profile = await repository(FakeAdapter(body: body)).getProfile();

    expect(profile.fullName, 'Sok Dara');
    expect(profile.location, 'Phnom Penh');
    expect(profile.phone, isNull);
  });

  test('an update sends all four fields, null clears', () async {
    final adapter = FakeAdapter(body: body);
    await repository(adapter).updateProfile(fullName: 'Sok Dara');

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/api/auth/me');
    expect(request.data, {
      'fullName': 'Sok Dara',
      'phone': null,
      'location': null,
      'bio': null,
    });
  });

  test('delete sends the password', () async {
    final adapter = FakeAdapter(statusCode: 204, body: '');
    await repository(adapter).deleteAccount('password1');

    final request = adapter.requests.single;
    expect(request.method, 'DELETE');
    expect(request.path, '/api/auth/me');
    expect(request.data, {'password': 'password1'});
  });

  test('keeps the error code and no network', () async {
    await expectLater(
      repository(
        FakeAdapter(statusCode: 409, body: '{"code": "PHONE_TAKEN"}'),
      ).updateProfile(fullName: 'Sok Dara'),
      apiError('PHONE_TAKEN'),
    );
    await expectLater(
      repository(FakeAdapter.offline()).getProfile(),
      apiError(ApiException.networkError),
    );
  });
}
