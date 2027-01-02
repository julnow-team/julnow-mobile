import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile.dart';
import '../data/profile_repository.dart';

// Keyed by the access token, so another login never sees this profile
final profileProvider = AsyncNotifierProvider.autoDispose
    .family<ProfileNotifier, Profile, String>((session) => ProfileNotifier());

class ProfileNotifier extends AsyncNotifier<Profile> {
  @override
  Future<Profile> build() => ref.watch(profileRepositoryProvider).getProfile();

  // The answer of a change is the new profile, no need to load it again
  void replace(Profile profile) => state = AsyncData(profile);
}
