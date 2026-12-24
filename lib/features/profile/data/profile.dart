// GET /api/auth/me
class Profile {
  const Profile({
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.location,
    this.bio,
  });

  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? location;
  final String? bio;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      location: json['location'] as String?,
      bio: json['bio'] as String?,
    );
  }
}
