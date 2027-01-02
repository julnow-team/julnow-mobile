import 'dart:typed_data';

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

  // No answer after sending: the photo may or may not be changed
  static const noAnswer = 'PHOTO_NO_ANSWER';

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

  // Sets or replaces the photo
  Future<Profile> savePhoto(ProfilePhoto photo, Uint8List bytes) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '$_path/${photo.name}',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
        }),
        // A photo takes longer than the other calls
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      return Profile.fromJson(response.data!);
    } on DioException catch (e) {
      if (_mayBeSaved(e)) throw const ApiException(code: noAnswer);
      // A proxy may answer 413 without our code
      if (e.response?.statusCode == 413) {
        throw const ApiException(code: 'PHOTO_TOO_LARGE', statusCode: 413);
      }
      throw ApiException.from(e);
    }
  }

  Future<Profile> removePhoto(ProfilePhoto photo) async {
    try {
      final response = await _dio.delete<Map<String, dynamic>>(
        '$_path/${photo.name}',
      );
      return Profile.fromJson(response.data!);
    } on DioException catch (e) {
      if (_mayBeSaved(e)) throw const ApiException(code: noAnswer);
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

  // A connection error or a connect timeout means nothing was sent
  bool _mayBeSaved(DioException e) {
    return switch (e.type) {
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.unknown => true,
      DioExceptionType.badResponse => e.response?.statusCode == 504,
      _ => false,
    };
  }
}
