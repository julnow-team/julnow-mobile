import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';

// Round profile photo, or a person when there is none
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.url, required this.radius});

  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return CircleAvatar(
      radius: radius,
      foregroundImage: url == null ? null : NetworkImage(photoUrl(url)),
      // The person stays when the photo does not load
      onForegroundImageError: url == null ? null : (error, stack) {},
      child: Icon(CupertinoIcons.person_fill, size: radius),
    );
  }
}
