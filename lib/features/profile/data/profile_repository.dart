import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(dioProvider));
});

// The user's own account, see api-contract.md (Profile)
class ProfileRepository {
  ProfileRepository(this._dio);

  static const _path = '/api/auth/me';

  final Dio _dio;

  Future<Profile> getProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(_path);
      return Profile.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  // All four are sent: a null clears the field
  Future<Profile> updateProfile({
    required String fullName,
    String? phone,
    String? location,
    String? bio,
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        _path,
        data: {
          'fullName': fullName,
          'phone': phone,
          'location': location,
          'bio': bio,
        },
      );
      return Profile.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> deleteAccount(String password) async {
    try {
      await _dio.delete<void>(_path, data: {'password': password});
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
