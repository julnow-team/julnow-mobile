// The two photos of a profile, the names are the paths of the API
enum ProfilePhoto { avatar, cover }

// GET /api/auth/me
class Profile {
  const Profile({
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.coverUrl,
    this.location,
    this.bio,
  });

  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? coverUrl;
  final String? location;
  final String? bio;

  String? photo(ProfilePhoto photo) => switch (photo) {
    ProfilePhoto.avatar => avatarUrl,
    ProfilePhoto.cover => coverUrl,
  };

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      coverUrl: json['coverUrl'] as String?,
      location: json['location'] as String?,
      bio: json['bio'] as String?,
    );
  }
}
