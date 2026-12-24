import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile.dart';
import '../data/profile_repository.dart';

// Keyed by the access token, so another login never sees this profile
final profileProvider = FutureProvider.autoDispose.family<Profile, String>(
  (ref, session) => ref.watch(profileRepositoryProvider).getProfile(),
);
